import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_monitor/src/disk_reader_io.dart';

void main() {
  test('el disco de escritorio se lee del sistema operativo', () async {
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) {
      return;
    }

    final usage = await readDesktopDiskUsage();

    expect(usage, isNotNull);
    expect(usage!.totalBytes, greaterThan(0));
    expect(usage.usedBytes, greaterThanOrEqualTo(0));
    expect(usage.usagePercent, greaterThanOrEqualTo(0));
    expect(usage.usagePercent, lessThanOrEqualTo(100));
  });
}
