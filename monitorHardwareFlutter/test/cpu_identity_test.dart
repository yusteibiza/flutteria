import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_monitor/src/cpu_identity.dart';

class _FakeAndroidDeviceInfo extends DeviceInfoPlugin {
  _FakeAndroidDeviceInfo(this.info);

  final AndroidDeviceInfo info;

  @override
  Future<AndroidDeviceInfo> get androidInfo async => info;
}

AndroidDeviceInfo _androidInfo({
  required String board,
  String hardware = '',
  String model = 'POCO F7',
}) {
  return AndroidDeviceInfo.fromMap(<String, dynamic>{
    'version': <String, dynamic>{
      'baseOS': '',
      'codename': 'REL',
      'incremental': '',
      'previewSdkInt': 0,
      'release': '15',
      'sdkInt': 35,
      'securityPatch': '',
    },
    'board': board,
    'bootloader': '',
    'brand': 'Xiaomi',
    'device': '',
    'display': '',
    'fingerprint': '',
    'hardware': hardware,
    'host': '',
    'id': '',
    'manufacturer': 'Xiaomi',
    'model': model,
    'product': '',
    'name': '',
    'supported32BitAbis': <String>[],
    'supported64BitAbis': <String>[],
    'supportedAbis': <String>[],
    'tags': '',
    'type': '',
    'isPhysicalDevice': true,
    'freeDiskSize': 0,
    'totalDiskSize': 0,
    'systemFeatures': <String>[],
    'isLowRamDevice': false,
    'physicalRamSize': 0,
    'availableRamSize': 0,
  });
}

const _gkiCpuInfo = 'processor : 0\n'
    'model name : AArch64 Processor rev 1 (aarch64)\n'
    'Features : fp asimd evtstrm aes pmull sha1 sha2 crc32\n';

void main() {
  test('prioriza la marca real devuelta por FFI', () async {
    final resolver = CpuIdentityResolver(
      readSocModel: () async => null,
      readProcCpuInfo: () async => throw StateError('no debe leerse'),
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'CPU real FFI');

    expect(brand, 'CPU real FFI');
  });

  test('detecta el POCO F7 con kernel GKI desde ro.soc.model', () async {
    final resolver = CpuIdentityResolver(
      plugin: _FakeAndroidDeviceInfo(_androidInfo(board: 'sun')),
      readSocModel: () async => 'QTI SM8735',
      readProcCpuInfo: () async => _gkiCpuInfo,
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'Unknown CPU');

    expect(brand, 'Qualcomm Snapdragon 8s Gen 4 (SM8735)');
  });

  test('no confunde el codename sun del POCO F7 con el 8 Elite', () async {
    final resolver = CpuIdentityResolver(
      plugin: _FakeAndroidDeviceInfo(_androidInfo(board: 'sun')),
      readSocModel: () async => null,
      readProcCpuInfo: () async => _gkiCpuInfo,
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'Unknown CPU');

    expect(brand, isNull);
  });

  test('detecta el SoC desde /proc/cpuinfo cuando incluye el ID', () async {
    final resolver = CpuIdentityResolver(
      readSocModel: () async => null,
      readProcCpuInfo: () async =>
          'Hardware : Qualcomm Technologies, Inc SM8735\n',
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'Unknown CPU');

    expect(brand, 'Qualcomm Snapdragon 8s Gen 4 (SM8735)');
  });

  test('no traduce codenames ambiguos como crow', () async {
    final resolver = CpuIdentityResolver(
      plugin: _FakeAndroidDeviceInfo(_androidInfo(board: 'crow')),
      readSocModel: () async => null,
      readProcCpuInfo: () async => _gkiCpuInfo,
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'Unknown CPU');

    expect(brand, isNull);
  });

  test('resuelve una sola vez cuando hay lecturas concurrentes', () async {
    var calls = 0;
    final resolver = CpuIdentityResolver(
      readSocModel: () async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return 'QTI SM8735';
      },
      readProcCpuInfo: () async => _gkiCpuInfo,
      isAndroid: () => true,
    );

    final brands = await Future.wait(<Future<String?>>[
      resolver.resolve(ffiBrand: 'Unknown CPU'),
      resolver.resolve(ffiBrand: 'Unknown CPU'),
    ]);

    expect(calls, 1);
    expect(
      brands,
      <String>['Qualcomm Snapdragon 8s Gen 4 (SM8735)', 'Qualcomm Snapdragon 8s Gen 4 (SM8735)'],
    );
  });

  test('no inventa un procesador cuando no hay datos reales', () async {
    final resolver = CpuIdentityResolver(
      readSocModel: () async => null,
      readProcCpuInfo: () async => '',
      isAndroid: () => true,
    );

    final brand = await resolver.resolve(ffiBrand: 'Unknown CPU');

    expect(brand, isNull);
  });
}
