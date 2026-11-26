import 'package:flutter/services.dart';

/// Canal nativo de Android para métricas de sistema no cubiertas por los
/// plugins de terceros.
class AndroidSystemChannel {
  static const MethodChannel _channel = MethodChannel(
    'hardware_monitor/system',
  );

  static Future<int?> logicalCores() async {
    try {
      final value = await _channel.invokeMethod<int>('logicalCores');
      return (value == null || value <= 0) ? null : value;
    } catch (_) {
      return null;
    }
  }

  /// Tiempo monotónico y tiempo de CPU consumido por el proceso, en ms.
  static Future<({int elapsedMs, int cpuMs})?> processCpuTimes() async {
    try {
      final values = await _channel.invokeListMethod<int>('processCpuTimes');
      if (values == null || values.length != 2 || values.any((v) => v < 0)) {
        return null;
      }
      return (elapsedMs: values[0], cpuMs: values[1]);
    } catch (_) {
      return null;
    }
  }

  /// Devuelve `[bytesRecibidos, bytesEnviados]` acumulados desde el arranque,
  /// o `null` si el dispositivo no ofrece estadísticas.
  static Future<List<int>?> networkBytes() async {
    try {
      final value = await _channel.invokeListMethod<int>('networkBytes');
      if (value == null || value.length < 2) return null;
      if (value[0] < 0 || value[1] < 0) return null;
      return <int>[value[0], value[1]];
    } catch (_) {
      return null;
    }
  }
}
