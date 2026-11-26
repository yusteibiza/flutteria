import 'dart:io';

import 'android_system_channel.dart';
import 'network_reader.dart';

/// Implementación nativa: Windows, Linux/Android y macOS.
///
/// Devuelve null cuando el comando del sistema falla o no hay información.
Future<NetworkBytes?> readPlatformNetworkBytes() async {
  try {
    if (Platform.isWindows) return await _readWindows();
    if (Platform.isAndroid) {
      // Android 10+ bloquea /proc/net/dev para apps normales.
      final stats = await _readAndroidTrafficStats();
      if (stats != null) return stats;
      return await _readProcNetDev();
    }
    if (Platform.isLinux) return await _readProcNetDev();
    if (Platform.isMacOS || Platform.isIOS) return await _readMacOs();
  } catch (_) {
    return null;
  }
  return null;
}

Future<NetworkBytes?> _readWindows() async {
  const script =
      r'Get-NetAdapterStatistics | ForEach-Object { "$($_.ReceivedBytes) $($_.SentBytes)" }';
  final result = await Process.run('powershell.exe', <String>[
    '-NoProfile',
    '-Command',
    script,
  ]);
  if (result.exitCode != 0) return null;

  var received = 0;
  var sent = 0;
  for (final line in result.stdout.toString().split(RegExp(r'\r?\n'))) {
    final parts = line.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) continue;
    received += int.tryParse(parts[0]) ?? 0;
    sent += int.tryParse(parts[1]) ?? 0;
  }
  return received + sent == 0 ? null : NetworkBytes(received, sent);
}

Future<NetworkBytes?> _readAndroidTrafficStats() async {
  final values = await AndroidSystemChannel.networkBytes();
  if (values == null) return null;
  // Cero es una lectura válida: permite establecer la base al arrancar.
  return NetworkBytes(values[0], values[1]);
}

Future<NetworkBytes?> _readProcNetDev() async {
  final file = File('/proc/net/dev');
  if (!await file.exists()) return null;
  final lines = await file.readAsLines();

  var received = 0;
  var sent = 0;
  for (final line in lines.skip(2)) {
    final colon = line.indexOf(':');
    if (colon < 0) continue;
    final values = line.substring(colon + 1).trim().split(RegExp(r'\s+'));
    if (values.length < 9) continue;
    received += int.tryParse(values[0]) ?? 0;
    sent += int.tryParse(values[8]) ?? 0;
  }
  return received + sent == 0 ? null : NetworkBytes(received, sent);
}

Future<NetworkBytes?> _readMacOs() async {
  final result = await Process.run('netstat', <String>['-ib']);
  if (result.exitCode != 0) return null;
  final lines = result.stdout.toString().split(RegExp(r'\r?\n'));

  int? inIndex;
  int? outIndex;
  for (final line in lines) {
    final parts = line.trim().split(RegExp(r'\s+'));
    final indexIn = parts.indexOf('Ibytes');
    final indexOut = parts.indexOf('Obytes');
    if (indexIn >= 0 && indexOut >= 0) {
      inIndex = indexIn;
      outIndex = indexOut;
      break;
    }
  }
  if (inIndex == null || outIndex == null) return null;

  var received = 0;
  var sent = 0;
  for (final line in lines) {
    final parts = line.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first == 'Name' || parts.first == 'lo0') {
      continue;
    }
    if (parts.length <= outIndex) continue;
    received += int.tryParse(parts[inIndex]) ?? 0;
    sent += int.tryParse(parts[outIndex]) ?? 0;
  }
  return received + sent == 0 ? null : NetworkBytes(received, sent);
}
