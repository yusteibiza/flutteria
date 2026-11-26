import 'dart:io';

/// Espacio de disco agregado del sistema, en bytes.
class DiskUsage {
  const DiskUsage(this.totalBytes, this.usedBytes, this.freeBytes);

  final int totalBytes;
  final int usedBytes;
  final int freeBytes;

  double get usagePercent =>
      totalBytes > 0 ? (usedBytes / totalBytes) * 100 : 0;
}

/// Lee el espacio total y libre del disco del sistema operativo.
///
/// `disk_space_plus` solo funciona en móvil, así que en escritorio se usan
/// comandos del sistema. Devuelve null si no se puede leer.
Future<DiskUsage?> readDesktopDiskUsage() async {
  try {
    if (Platform.isWindows) return await _readWindows();
    if (Platform.isLinux || Platform.isMacOS) return await _readDf();
  } catch (_) {
    return null;
  }
  return null;
}

Future<DiskUsage?> _readWindows() async {
  // Un par por línea evita mezclar el Size de un disco con el FreeSpace
  // ausente del siguiente.
  const script =
      r"Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object { if ($_.FreeSpace -ne $null) { '{0} {1}' -f $_.Size, $_.FreeSpace } }";
  final result = await Process.run('powershell.exe', <String>[
    '-NoProfile',
    '-Command',
    script,
  ]);
  if (result.exitCode != 0) return null;

  final lines = result.stdout
      .toString()
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  var total = 0;
  var free = 0;
  for (final line in lines) {
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length != 2) continue;
    final size = int.tryParse(parts[0]);
    final freeSpace = int.tryParse(parts[1]);
    if (size == null ||
        freeSpace == null ||
        size <= 0 ||
        freeSpace < 0 ||
        freeSpace > size) {
      continue;
    }
    total += size;
    free += freeSpace;
  }
  if (total <= 0) return null;
  return DiskUsage(total, total - free, free);
}

Future<DiskUsage?> _readDf() async {
  final result = await Process.run('df', <String>['-k', '/']);
  if (result.exitCode != 0) return null;

  final lines = result.stdout.toString().split(RegExp(r'\r?\n'));
  if (lines.length < 2) return null;
  final parts = lines[1].trim().split(RegExp(r'\s+'));
  if (parts.length < 4) return null;

  final total = (int.tryParse(parts[1]) ?? 0) * 1024;
  final used = (int.tryParse(parts[2]) ?? 0) * 1024;
  final free = (int.tryParse(parts[3]) ?? 0) * 1024;
  if (total <= 0) return null;
  return DiskUsage(total, used, free);
}
