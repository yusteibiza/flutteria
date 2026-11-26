import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../hardware_service.dart';
import '../models.dart';
import 'dialogs.dart';
import 'metric_card.dart';

/// Pantalla principal del monitor.
///
/// El servicio se inyecta para poder ejecutar los tests sin plugins nativos.
class HardwareDashboard extends StatefulWidget {
  const HardwareDashboard({
    super.key,
    this.service,
    this.config,
    this.onSettingsSaved,
  });

  final HardwareService? service;
  final HardwareConfig? config;
  final Future<void> Function()? onSettingsSaved;

  @override
  State<HardwareDashboard> createState() => _HardwareDashboardState();
}

class _HardwareDashboardState extends State<HardwareDashboard> {
  late final HardwareService _service;
  late final HardwareConfig _config;
  StreamSubscription<HardwareSnapshot>? _subscription;
  HardwareSnapshot _snapshot = HardwareSnapshot(timestamp: DateTime.now());
  final List<ActivityEntry> _activity = <ActivityEntry>[];
  String? _initError;
  bool _ready = false;
  DateTime? _lastSampleEventAt;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? createHardwareService();
    _config = widget.config ?? HardwareConfig();
    _activity.add(
      ActivityEntry(
        time: DateTime.now(),
        title: 'Monitor iniciado',
        detail: 'Esperando la primera lectura de hardware',
      ),
    );
    unawaited(_boot());
  }

  Future<void> _boot() async {
    try {
      await _config.init();
      await _service.setInterval(_effectiveInterval());
      _subscribe();
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _initError = 'No se pudo inicializar: $error');
    }
  }

  Duration _effectiveInterval() {
    final base = _config.interval;
    if (_config.highBatteryMode && base.inSeconds < 5) {
      return const Duration(seconds: 5);
    }
    return base;
  }

  Future<void> _subscribe() async {
    await _subscription?.cancel();
    _subscription = _service
        .watch(interval: _effectiveInterval())
        .listen(
          _onSnapshot,
          onError: (Object error) {
            if (!mounted) return;
            setState(() {
              _snapshot = HardwareSnapshot(
                timestamp: DateTime.now(),
                errorMessage: 'Error del servicio: $error',
              );
            });
          },
        );
  }

  void _onSnapshot(HardwareSnapshot snapshot) {
    if (!mounted) return;
    final previous = _snapshot;
    final events = <ActivityEntry>[];

    ActivityEntry? sampleEntry;
    final lastSample = _lastSampleEventAt;
    final shouldLogSample =
        lastSample == null ||
        snapshot.timestamp.difference(lastSample) >=
            const Duration(seconds: 10);
    if (shouldLogSample) {
      // Solo se registran valores medidos. Si falla el plugin de CPU/RAM,
      // la red sigue siendo real y merece aparecer en la actividad.
      final detail = <String>[];
      final cpu = snapshot.cpuUsage;
      final appCpu = snapshot.cpuAppUsage;
      if (cpu != null) {
        detail.add('CPU ${cpu.toStringAsFixed(1)} %');
      } else if (appCpu != null) {
        detail.add('CPU de la app ${appCpu.toStringAsFixed(2)} %');
      }
      if (snapshot.realData && snapshot.memoryTotalBytes > 0) {
        detail.add('RAM ${snapshot.memoryUsage.toStringAsFixed(1)} %');
      }
      final incoming = snapshot.networkInBytesPerSec;
      final outgoing = snapshot.networkOutBytesPerSec;
      if (incoming != null && outgoing != null) {
        detail.add(
          'RED ${_formatRate(incoming)} ↓ / ${_formatRate(outgoing)} ↑',
        );
      }
      if (detail.isNotEmpty) {
        sampleEntry = ActivityEntry(
          time: snapshot.timestamp,
          title: 'Lectura actualizada',
          detail: detail.join(' · '),
        );
        _lastSampleEventAt = snapshot.timestamp;
      }
    }

    void alertIfRising({
      required String title,
      required String detail,
      required double before,
      required double now,
      required double limit,
    }) {
      if (before < limit && now >= limit) {
        events.add(
          ActivityEntry(time: snapshot.timestamp, title: title, detail: detail),
        );
      }
    }

    if (previous.cpuUsage case final before?) {
      if (snapshot.cpuUsage case final now?) {
        alertIfRising(
          title: 'CPU alta',
          detail: 'Uso superior al 80 %',
          before: before,
          now: now,
          limit: 80,
        );
      }
    }
    alertIfRising(
      title: 'Memoria alta',
      detail: 'Uso superior al 85 %',
      before: previous.memoryUsage,
      now: snapshot.memoryUsage,
      limit: 85,
    );
    alertIfRising(
      title: 'Disco casi lleno',
      detail: 'Uso superior al 90 %',
      before: previous.diskUsage,
      now: snapshot.diskUsage,
      limit: 90,
    );
    final battery = snapshot.batteryLevel;
    if (battery != null &&
        previous.batteryLevel != null &&
        previous.batteryLevel! > 20 &&
        battery <= 20) {
      events.add(
        ActivityEntry(
          time: snapshot.timestamp,
          title: 'Batería baja',
          detail: 'Quedan ${battery.toStringAsFixed(0)} %',
        ),
      );
    }

    // Las alertas van delante: una lectura periódica no debe ocultarlas.
    if (sampleEntry != null) events.add(sampleEntry);

    setState(() {
      _snapshot = snapshot;
      if (events.isNotEmpty) _activity.insertAll(0, events);
      if (_activity.length > 10) {
        _activity.removeRange(10, _activity.length);
      }
    });
  }

  Future<void> _applySettings() async {
    // watch(interval:) ya actualiza el intervalo y reinicia el servicio.
    // Llamar además a setInterval provocaría un segundo reinicio.
    await widget.onSettingsSaved?.call();
    if (!mounted) return;
    await _subscribe();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _showSettings() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => SettingsDialog(config: _config),
    );
    if (saved == true && mounted) await _applySettings();
  }

  Future<void> _showDeviceSelector() async {
    await showDialog<void>(
      context: context,
      builder: (context) =>
          DeviceSelectionDialog(config: _config, onSaved: _applySettings),
    );
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_service.dispose());
    super.dispose();
  }

  bool get _maskValues => _config.hideValues || _config.locked;

  String _mask(String value) => _maskValues ? '•••' : value;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hardware Monitor Flutter'),
        actions: [
          IconButton(
            icon: Icon(_config.locked ? Icons.lock_open : Icons.lock_outline),
            tooltip: _config.locked ? 'Desbloquear datos' : 'Bloquear datos',
            onPressed: () async {
              await _config.setLocked(!_config.locked);
              if (mounted) setState(() {});
            },
          ),
          IconButton.filledTonal(
            icon: const Icon(Icons.settings),
            tooltip: 'Configuración',
            onPressed: _showSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _initError != null
              ? _buildError()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 12),
                    _buildDeviceSelector(),
                    const SizedBox(height: 12),
                    if (_snapshot.errorMessage != null &&
                        _snapshot.errorMessage!.isNotEmpty)
                      _buildWarning(),
                    const SizedBox(height: 12),
                    _buildMetrics(),
                    const SizedBox(height: 12),
                    _buildActivity(),
                    const SizedBox(height: 12),
                    _buildSystemInfo(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildError() => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(_initError!),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              setState(() => _initError = null);
              unawaited(_boot());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );

  Widget _buildWarning() => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: ListTile(
      leading: const Icon(Icons.info_outline),
      title: Text(_snapshot.errorMessage!),
      subtitle: const Text('Algunas métricas pueden no estar disponibles.'),
    ),
  );

  Widget _buildHeader() {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: const Icon(Icons.home),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _config.deviceName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    _maskValues ? 'Datos ocultos' : 'Monitoreo en tiempo real',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Text(
              _formatTime(_snapshot.timestamp),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceSelector() => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ListTile(
          title: Text('Dispositivo activo: ${_config.activeDevice}'),
          subtitle: const Text('Hasta 5 dispositivos'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: FilledButton.tonalIcon(
            onPressed: _showDeviceSelector,
            icon: const Icon(Icons.devices_rounded),
            label: const Text('Seleccionar'),
          ),
        ),
      ],
    ),
  );

  Widget _buildMetrics() {
    final snapshot = _snapshot;
    final batteryText = snapshot.batteryLevel == null
        ? 'No disponible'
        : '${snapshot.batteryLevel!.toStringAsFixed(0)} % ${_batteryStateText(snapshot.batteryState)}';

    final systemCpu = snapshot.cpuUsage;
    final appCpu = snapshot.cpuAppUsage;
    final cpuValue = systemCpu != null
        ? '${systemCpu.toStringAsFixed(1)} %'
        : appCpu != null
        ? 'App: ${appCpu.toStringAsFixed(2)} %'
        : 'N/D';
    final memoryAvailable = snapshot.realData && snapshot.memoryTotalBytes > 0;
    final diskAvailable = snapshot.realData && snapshot.diskTotalBytes > 0;
    // La red se mide por canales propios del SO, no depende de que el
    // plugin de CPU/RAM esté funcionando.
    final networkAvailable = snapshot.networkInBytesPerSec != null;
    final gpuAvailable = snapshot.realData && snapshot.gpuUsage != null;
    final batteryAvailable = snapshot.batteryLevel != null;

    final cards = <Widget>[
      MetricCard(
        label: 'CPU',
        value: _mask(cpuValue),
        detail: systemCpu == null && appCpu != null
            ? _mask('Global: N/D · 100 % = un hilo lógico')
            : null,
        icon: Icons.developer_board,
        progress: _maskValues || systemCpu == null ? null : systemCpu / 100,
        accent: Colors.deepPurple,
      ),
      MetricCard(
        label: 'RAM',
        value: _mask(
          memoryAvailable
              ? '${snapshot.memoryUsage.toStringAsFixed(1)} %'
              : 'N/D',
        ),
        detail: _mask(
          memoryAvailable
              ? '${_formatBytes(snapshot.memoryUsedBytes)} / ${_formatBytes(snapshot.memoryTotalBytes)}'
              : 'Sin datos nativos',
        ),
        icon: Icons.memory,
        progress: memoryAvailable && !_maskValues
            ? snapshot.memoryUsage / 100
            : null,
        accent: Colors.teal,
      ),
      MetricCard(
        label: 'DISCO',
        value: _mask(
          diskAvailable ? '${snapshot.diskUsage.toStringAsFixed(1)} %' : 'N/D',
        ),
        detail: _mask(
          diskAvailable
              ? '${_formatBytes(snapshot.diskUsedBytes)} / ${_formatBytes(snapshot.diskTotalBytes)}'
              : 'Sin datos nativos',
        ),
        icon: Icons.storage,
        progress: diskAvailable && !_maskValues
            ? snapshot.diskUsage / 100
            : null,
        accent: Colors.indigo,
      ),
      MetricCard(
        label: 'RED',
        value: _mask(
          networkAvailable
              ? '${_formatRate(snapshot.networkInBytesPerSec!)} ↓'
              : 'N/D',
        ),
        detail: _mask(
          !networkAvailable || snapshot.networkOutBytesPerSec == null
              ? 'Sin datos de red'
              : '${_formatRate(snapshot.networkOutBytesPerSec!)} ↑',
        ),
        icon: Icons.data_usage,
        accent: Colors.orange,
      ),
      MetricCard(
        label: 'GPU',
        value: _mask(
          gpuAvailable ? '${snapshot.gpuUsage!.toStringAsFixed(1)} %' : 'N/D',
        ),
        detail: _mask(
          gpuAvailable
              ? (snapshot.gpuModel ?? 'Sin modelo disponible')
              : 'Sin GPU disponible',
        ),
        icon: Icons.desktop_windows,
        progress: gpuAvailable && !_maskValues
            ? snapshot.gpuUsage! / 100
            : null,
        accent: Colors.pink,
      ),
      MetricCard(
        label: 'BATERÍA',
        value: _mask(batteryAvailable ? batteryText : 'N/D'),
        detail: _mask(
          batteryAvailable ? 'Estado del sistema' : 'Sin sensor de batería',
        ),
        icon: Icons.battery_5_bar,
        progress: batteryAvailable && !_maskValues
            ? snapshot.batteryLevel! / 100
            : null,
        accent: Colors.green,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final columns = constraints.maxWidth < 360
            ? 1
            : constraints.maxWidth < 650
            ? 2
            : constraints.maxWidth < 1000
            ? 3
            : 4;
        if (columns == 1) {
          return Column(
            spacing: spacing,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cards,
          );
        }

        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Column(
          spacing: spacing,
          children: [
            for (var start = 0; start < cards.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  spacing: spacing,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final card in cards.skip(start).take(columns))
                      SizedBox(width: cardWidth, child: card),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildActivity() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Actividad reciente',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_activity.isEmpty)
            Text(
              'Sin eventos recientes',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            ..._activity
                .take(5)
                .map(
                  (entry) => ListTile(
                    dense: true,
                    leading: Text(entry.formattedTime),
                    title: Text(entry.title),
                    subtitle: Text(_mask(entry.detail)),
                  ),
                ),
        ],
      ),
    ),
  );

  Widget _buildSystemInfo() {
    final snapshot = _snapshot;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Info del sistema',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _infoRow('Sistema operativo', snapshot.platform),
            _infoRow('Procesador', snapshot.cpuBrand),
            _infoRow('Núcleos', _coreText(snapshot)),
            _infoRow('RAM total', _formatBytes(snapshot.memoryTotalBytes)),
            _infoRow('Disco total', _formatBytes(snapshot.diskTotalBytes)),
            _infoRow(
              'Datos',
              snapshot.realData || snapshot.cpuUsage != null
                  ? 'Lecturas reales del sistema'
                  : snapshot.cpuAppUsage != null
                  ? 'Uso de CPU de la app'
                  : 'Esperando lecturas reales',
            ),
            _infoRow('Intervalo', '${_effectiveInterval().inSeconds} s'),
            if (!_ready) const LinearProgressIndicator(minHeight: 3),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Text(_mask(value))),
      ],
    ),
  );

  String _coreText(HardwareSnapshot snapshot) {
    if (snapshot.cpuPhysicalCores > 0 && snapshot.cpuLogicalCores > 0) {
      return '${snapshot.cpuPhysicalCores} físicos / ${snapshot.cpuLogicalCores} lógicos';
    }
    if (snapshot.cpuLogicalCores > 0) {
      return '${snapshot.cpuLogicalCores} lógicos';
    }
    if (snapshot.cpuPhysicalCores > 0) {
      return '${snapshot.cpuPhysicalCores} físicos';
    }
    return 'N/D';
  }

  String _batteryStateText(BatteryLevelState state) {
    switch (state) {
      case BatteryLevelState.charging:
        return 'Cargando';
      case BatteryLevelState.discharging:
        return 'Descargando';
      case BatteryLevelState.full:
        return 'Completa';
      case BatteryLevelState.connectedNotCharging:
        return 'Conectada, sin cargar';
      case BatteryLevelState.unknown:
        return 'Desconocido';
    }
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}:'
      '${time.second.toString().padLeft(2, '0')}';

  String _formatBytes(int bytes) {
    if (bytes <= 0) return 'N/D';
    const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
  }

  String _formatRate(int bytesPerSecond) {
    if (bytesPerSecond >= 1024 * 1024) {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
    return '${(bytesPerSecond / 1024).toStringAsFixed(1)} KB/s';
  }
}
