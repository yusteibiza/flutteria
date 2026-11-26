import 'network_reader_stub.dart' if (dart.library.io) 'network_reader_io.dart';

/// Contadores acumulados de red leídos del sistema operativo.
class NetworkBytes {
  const NetworkBytes(this.received, this.sent);

  final int received;
  final int sent;
}

/// Lee los bytes acumulados de red, o null si la plataforma no lo permite.
///
/// La implementación se selecciona en tiempo de compilación para que
/// `dart:io` nunca se incluya en una compilación web.
Future<NetworkBytes?> readNetworkBytes() => readPlatformNetworkBytes();
