import 'dart:async';
import 'dart:io';

import 'package:battery_plus/battery_plus.dart' as bp;
import 'package:easy_monitoring/easy_monitoring.dart' as em;
import 'package:system_monitor_kit/system_monitor_kit.dart' as smk;

import 'android_cpu_reader.dart';
import 'android_system_channel.dart';
import 'cpu_identity.dart';
import 'disk_reader_io.dart';
import 'hardware_service.dart';
import 'models.dart';
import 'network_reader.dart';

/// Servicio nativo: combina métricas reales de CPU/RAM/GPU con disco,
/// batería y tráfico de red leídos del sistema operativo.
class NativeHardwareService implements HardwareService {
  NativeHardwareService({
    this.interval = const Duration(seconds: 2),
    CpuIdentityResolver? cpuIdentityResolver,
  }) : _cpuIdentity = cpuIdentityResolver ?? CpuIdentityResolver();

  final em.EasyMonitoring _monitor = em.EasyMonitoring.instance;
  final smk.SystemMonitor _systemMonitor = smk.SystemMonitor();
  final bp.Battery? _linuxBattery = Platform.isLinux ? bp.Battery() : null;
  final CpuIdentityResolver _cpuIdentity;
  final AndroidCpuReader? _androidCpu = Platform.isAndroid
      ? AndroidCpuReader()
      : null;
  final StreamController<HardwareSnapshot> _controller =
      StreamController<HardwareSnapshot>.broadcast();

  Duration interval;
  StreamSubscription<em.SystemMetrics>? _subscription;
  Timer? _timer;
  em.SystemMetrics? _lastMetrics;
  NetworkBytes? _lastNetworkBytes;
  DateTime? _lastNetworkTime;
  int _networkInRate = 0;
  int _networkOutRate = 0;
  String? _pendingError;
  bool _emitting = false;
  int? _androidLogicalCores;

  /// Crea el servicio con el intervalo solicitado.
  static HardwareService create({
    Duration interval = const Duration(seconds: 2),
    CpuIdentityResolver? cpuIdentityResolver,
  }) => NativeHardwareService(
    interval: interval,
    cpuIdentityResolver: cpuIdentityResolver,
  );

  @override
  Stream<HardwareSnapshot> watch({Duration? interval}) {
    if (interval != null) this.interval = interval;
    _start();
    return _controller.stream;
  }

  void _start() {
    _subscription?.cancel();
    _timer?.cancel();
    _lastMetrics = null;
    _pendingError = null;

    _subscription = _monitor
        .metricsStream(interval: interval)
        .listen(
          (metrics) {
            _lastMetrics = metrics;
            unawaited(_emit());
          },
          onError: (Object error) {
            // No reutilizar la última muestra como si fuera una lectura actual.
            _lastMetrics = null;
            _pendingError = 'Monitor nativo: $error';
            unawaited(_emit());
          },
        );

    _timer = Timer.periodic(interval, (_) => unawaited(_emit()));
    unawaited(_emit());
  }

  Future<void> _emit() async {
    if (_emitting || _controller.isClosed) return;
    _emitting = true;
    try {
      final snapshot = await _gather(pendingError: _takePendingError());
      if (!_controller.isClosed) _controller.add(snapshot);
    } catch (error) {
      if (!_controller.isClosed) {
        _controller.add(
          HardwareSnapshot(
            timestamp: DateTime.now(),
            errorMessage: 'Error al leer métricas: $error',
            platform: Platform.operatingSystem,
          ),
        );
      }
    } finally {
      _emitting = false;
    }
  }

  String? _takePendingError() {
    final error = _pendingError;
    _pendingError = null;
    return error;
  }

  @override
  Future<HardwareSnapshot> readOnce() async {
    var pendingError = _takePendingError();
    try {
      _lastMetrics = await _monitor.getSystemMetrics();
    } catch (error) {
      _lastMetrics = null;
      pendingError = 'Monitor nativo: $error';
    }
    return _gather(pendingError: pendingError);
  }

  Future<HardwareSnapshot> _gather({String? pendingError}) async {
    final errors = <String>[?pendingError];
    final disk = await _readDisk(errors);
    final battery = await _readBattery(errors);
    await _updateNetworkRates();

    final cpu = _lastMetrics?.cpu;
    final memory = _lastMetrics?.memory;
    final gpu = _lastMetrics?.gpu;
    final androidCpu = await _androidCpu?.read();
    final gpuAvailable = gpu?.available ?? false;

    return HardwareSnapshot(
      timestamp: DateTime.now(),
      cpuUsage: androidCpu != null
          ? androidCpu.system
          : cpu != null && cpu.usagePercent.isFinite
          ? _clamp(cpu.usagePercent)
          : null,
      cpuAppUsage: androidCpu?.app,
      cpuBrand: await _resolveCpuBrand(cpu?.brand) ?? 'Desconocido',
      cpuPhysicalCores: cpu?.physicalCores ?? 0,
      cpuLogicalCores: await _resolveLogicalCores(cpu?.logicalCores) ?? 0,
      memoryUsage: _clamp(memory?.usagePercent ?? 0),
      memoryUsedBytes: memory?.usedMemoryBytes ?? 0,
      memoryTotalBytes: memory?.totalMemoryBytes ?? 0,
      diskUsage: _clamp(disk?.usagePercent ?? 0),
      diskUsedBytes: disk?.usedBytes ?? 0,
      diskTotalBytes: disk?.totalBytes ?? 0,
      gpuUsage: gpuAvailable ? _clamp(gpu!.usagePercent) : null,
      gpuModel: gpu != null && gpuAvailable && gpu.model.isNotEmpty
          ? gpu.model
          : null,
      batteryLevel: battery?.level.toDouble(),
      batteryState: battery?.state ?? BatteryLevelState.unknown,
      networkInBytesPerSec: _lastNetworkBytes == null ? null : _networkInRate,
      networkOutBytesPerSec: _lastNetworkBytes == null ? null : _networkOutRate,
      realData: _lastMetrics != null,
      errorMessage: errors.isEmpty ? null : errors.join(' · '),
      platform: Platform.operatingSystem,
    );
  }

  Future<int?> _resolveLogicalCores(int? ffiCores) async {
    if (ffiCores != null && ffiCores > 0) return ffiCores;
    if (!Platform.isAndroid) return ffiCores;
    return _androidLogicalCores ??= await AndroidSystemChannel.logicalCores();
  }

  Future<String?> _resolveCpuBrand(String? ffiBrand) async {
    try {
      return await _cpuIdentity.resolve(ffiBrand: ffiBrand);
    } catch (_) {
      return null;
    }
  }

  /// En móvil se usa el plugin; en escritorio se consulta directamente al SO
  /// porque `disk_space_plus` no tiene implementación desktop.
  Future<DiskUsage?> _readDisk(List<String> errors) async {
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        final info = await _systemMonitor.getDiskInfo();
        if (info.totalSpace > 0) {
          return DiskUsage(info.totalSpace, info.usedSpace, info.freeSpace);
        }
        return null;
      } catch (error) {
        errors.add('Disco: $error');
        return null;
      }
    }

    final usage = await readDesktopDiskUsage();
    if (usage == null) errors.add('Disco: no se pudo leer del sistema');
    return usage;
  }

  Future<({int level, BatteryLevelState state})?> _readBattery(
    List<String> errors,
  ) async {
    final linuxBattery = _linuxBattery;
    if (linuxBattery != null) {
      // Linux exposes level and state, but not isInBatterySaveMode.
      try {
        final state = switch (await linuxBattery.batteryState) {
          bp.BatteryState.charging => BatteryLevelState.charging,
          bp.BatteryState.discharging => BatteryLevelState.discharging,
          bp.BatteryState.full => BatteryLevelState.full,
          bp.BatteryState.connectedNotCharging =>
            BatteryLevelState.connectedNotCharging,
          bp.BatteryState.unknown => BatteryLevelState.unknown,
        };
        if (state == BatteryLevelState.unknown) return null;
        final level = await linuxBattery.batteryLevel;
        return level >= 0 && level <= 100 ? (level: level, state: state) : null;
      } catch (_) {
        // UPower or the battery may be absent, for example in WSL.
        return null;
      }
    }
    try {
      final info = await _systemMonitor.getBatteryInfo();
      if (info.level < 0 ||
          info.level > 100 ||
          info.state == smk.BatteryState.unknown) {
        return null;
      }
      return (level: info.level, state: _mapBatteryState(info.state));
    } catch (error) {
      errors.add('Batería: $error');
      return null;
    }
  }

  Future<void> _updateNetworkRates() async {
    final bytes = await readNetworkBytes();
    if (bytes == null) {
      _networkInRate = 0;
      _networkOutRate = 0;
      _lastNetworkBytes = null;
      _lastNetworkTime = null;
      return;
    }

    final now = DateTime.now();
    final previous = _lastNetworkBytes;
    final previousTime = _lastNetworkTime;
    if (previous != null && previousTime != null) {
      final seconds = now.difference(previousTime).inMilliseconds / 1000.0;
      if (seconds > 0) {
        _networkInRate = _deltaRate(
          bytes.received - previous.received,
          seconds,
        );
        _networkOutRate = _deltaRate(bytes.sent - previous.sent, seconds);
      }
    }
    _lastNetworkBytes = bytes;
    _lastNetworkTime = now;
  }

  int _deltaRate(int delta, double seconds) =>
      delta <= 0 ? 0 : (delta / seconds).round();

  BatteryLevelState _mapBatteryState(smk.BatteryState state) {
    switch (state) {
      case smk.BatteryState.charging:
        return BatteryLevelState.charging;
      case smk.BatteryState.discharging:
        return BatteryLevelState.discharging;
      case smk.BatteryState.full:
        return BatteryLevelState.full;
      case smk.BatteryState.unknown:
        return BatteryLevelState.unknown;
    }
  }

  double _clamp(double value) => value.isFinite ? value.clamp(0.0, 100.0) : 0;

  @override
  Future<void> setInterval(Duration newInterval) async {
    if (interval == newInterval) return;
    interval = newInterval;
    if (_controller.hasListener) _start();
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    _lastMetrics = null;
    _pendingError = null;
    await _controller.close();
  }
}

HardwareService createPlatformHardwareService({
  Duration interval = const Duration(seconds: 2),
}) => NativeHardwareService.create(interval: interval);
