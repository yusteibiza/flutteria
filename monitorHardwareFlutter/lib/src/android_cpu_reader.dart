import 'dart:convert';
import 'dart:io';

import 'android_system_channel.dart';

typedef AndroidCpuUsage = ({double? system, double? app});

/// Delivers independent readings for the device and the current app.
class AndroidCpuReader {
  final _clock = Stopwatch()..start();
  final _samples = AndroidCpuSamples();
  Future<AndroidCpuUsage>? _pending;
  int? _lastReadMs;
  AndroidCpuUsage _lastUsage = (system: null, app: null);

  Future<AndroidCpuUsage> read() {
    return _pending ??= _read().whenComplete(() => _pending = null);
  }

  Future<AndroidCpuUsage> _read() async {
    final now = _clock.elapsedMilliseconds;
    final lastRead = _lastReadMs;
    // The plugin and the timer can request a snapshot almost simultaneously.
    if (lastRead != null && now - lastRead < 500) return _lastUsage;
    _lastReadMs = now;
    final (stat, process) = await (
      _readSystemStat(),
      AndroidSystemChannel.processCpuTimes(),
    ).wait;
    return _lastUsage = _samples.update(stat: stat, process: process);
  }

  static Future<String?> _readSystemStat() async {
    try {
      return await File('/proc/stat')
          .openRead()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .first;
    } on FileSystemException {
      return null; // Android may restrict access to the system counters.
    } on StateError {
      return null; // Empty file.
    }
  }
}

/// Converts differences between successive counters into CPU percentages.
class AndroidCpuSamples {
  ({int total, int idle, int ioWait})? _system;
  ({int elapsedMs, int cpuMs})? _process;

  AndroidCpuUsage update({
    required String? stat,
    required ({int elapsedMs, int cpuMs})? process,
  }) {
    final system = _parseSystemStat(stat);
    final previousSystem = _system;
    final previousProcess = _process;
    _system = system;
    _process = process;

    double? systemUsage;
    if (system != null && previousSystem != null) {
      final total = system.total - previousSystem.total;
      final idle = system.idle - previousSystem.idle;
      final ioWait = system.ioWait - previousSystem.ioWait;
      if (idle >= 0 && ioWait >= 0) {
        systemUsage = _percent(total - idle - ioWait, total);
      }
    }
    final appUsage = process == null || previousProcess == null
        ? null
        : _percent(
            process.cpuMs - previousProcess.cpuMs,
            process.elapsedMs - previousProcess.elapsedMs,
          );
    return (system: systemUsage, app: appUsage);
  }

  static ({int total, int idle, int ioWait})? _parseSystemStat(String? line) {
    if (line == null) return null;
    final fields = line.trim().split(RegExp(r'\s+'));
    if (fields.length < 5 || fields.first != 'cpu') return null;
    // Exclude guest and guest_nice, already included in user and nice.
    final ticks = fields.skip(1).take(8).map(int.tryParse).toList();
    if (ticks.any((tick) => tick == null || tick < 0)) return null;
    return (
      total: ticks.fold(0, (total, tick) => total + tick!),
      idle: ticks[3]!,
      ioWait: ticks.length > 4 ? ticks[4]! : 0,
    );
  }

  static double? _percent(int busy, int total) =>
      total <= 0 || busy < 0 ? null : busy * 100.0 / total;
}
