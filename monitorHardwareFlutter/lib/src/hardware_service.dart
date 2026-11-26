import 'dart:async';

import 'models.dart';
import 'hardware_service_stub.dart'
    if (dart.library.io) 'hardware_service_io.dart';

/// Contrato común para leer métricas de hardware.
///
/// La UI depende de esta abstracción para poder sustituir la implementación
/// nativa por una falsa en los tests o por un stub en la web.
abstract class HardwareService {
  /// Flujo de instantáneas. Emite una primera muestra al suscribirse.
  Stream<HardwareSnapshot> watch({Duration? interval});

  /// Lectura puntual de todas las métricas disponibles.
  Future<HardwareSnapshot> readOnce();

  /// Cambia el intervalo de muestreo del flujo activo.
  Future<void> setInterval(Duration interval);

  /// Libera temporizadores, suscripciones y controladores.
  Future<void> dispose();
}

/// Crea el servicio adecuado para la plataforma actual.
HardwareService createHardwareService({
  Duration interval = const Duration(seconds: 2),
}) => createPlatformHardwareService(interval: interval);
