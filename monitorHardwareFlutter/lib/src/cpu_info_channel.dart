import 'package:flutter/services.dart';

/// Canal nativo de Android para leer propiedades del SoC que
/// `device_info_plus` no expone.
class AndroidCpuInfoChannel {
  static const MethodChannel _channel = MethodChannel(
    'hardware_monitor/system',
  );

  /// `ro.soc.model`, por ejemplo `QTI SM8735` en el POCO F7.
  /// Devuelve `null` fuera de Android o si la propiedad no existe.
  static Future<String?> socModel() async {
    try {
      final value = await _channel.invokeMethod<String>('socModel');
      final trimmed = value?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } catch (_) {
      return null;
    }
  }
}
