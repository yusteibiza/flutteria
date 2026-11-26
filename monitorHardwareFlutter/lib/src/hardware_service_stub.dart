import 'dart:async';

import 'hardware_service.dart';
import 'models.dart';

/// Servicio para compilaciones web, donde no existen APIs nativas de hardware.
///
/// No inventa cifras: muestra el estado como no disponible y deja claro que
/// los datos no son reales.
class WebHardwareService implements HardwareService {
  WebHardwareService({this.interval = const Duration(seconds: 2)}) {
    _controller = StreamController<HardwareSnapshot>.broadcast(
      onListen: _startTimer,
      onCancel: _stopTimer,
    );
  }

  late final StreamController<HardwareSnapshot> _controller;

  Duration interval;
  Timer? _timer;

  static HardwareService create({
    Duration interval = const Duration(seconds: 2),
  }) => WebHardwareService(interval: interval);

  @override
  Stream<HardwareSnapshot> watch({Duration? interval}) {
    if (interval != null && interval != this.interval) {
      this.interval = interval;
      if (_controller.hasListener) _startTimer();
    }
    return _controller.stream;
  }

  void _startTimer() {
    _stopTimer();
    //onListen ya tiene un suscriptor registrado; el microtask evita emitir
    // durante la propia fase de suscripción.
    unawaited(
      Future<void>.microtask(() {
        if (!_controller.isClosed) _controller.add(_snapshot());
      }),
    );
    _timer = Timer.periodic(interval, (_) {
      if (!_controller.isClosed) _controller.add(_snapshot());
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  HardwareSnapshot _snapshot() => HardwareSnapshot(
    timestamp: DateTime.now(),
    errorMessage: 'Las métricas nativas no están disponibles en la web.',
    platform: 'web',
  );

  @override
  Future<HardwareSnapshot> readOnce() async => _snapshot();

  @override
  Future<void> setInterval(Duration newInterval) async {
    if (interval == newInterval) return;
    interval = newInterval;
    if (_controller.hasListener) _startTimer();
  }

  @override
  Future<void> dispose() async {
    _stopTimer();
    if (!_controller.isClosed) await _controller.close();
  }
}

HardwareService createPlatformHardwareService({
  Duration interval = const Duration(seconds: 2),
}) => WebHardwareService.create(interval: interval);
