import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

import 'cpu_info_channel.dart';

/// Resuelve la identidad del procesador cuando la librería nativa no la
/// expone. En Android, `sysinfo` suele devolver `Unknown CPU` y los kernels
/// GKI 2.0 ya no incluyen el SoC en `/proc/cpuinfo`. Por eso se consultan,
/// en orden de fiabilidad, la propiedad `ro.soc.model`, `/proc/cpuinfo` y
/// `android.os.Build`. Solo se aceptan cadenas que identifiquen un SoC;
/// nunca se usa el modelo del teléfono como si fuera el procesador.
class CpuIdentityResolver {
  CpuIdentityResolver({
    DeviceInfoPlugin? plugin,
    Future<String?> Function()? readSocModel,
    Future<String> Function()? readProcCpuInfo,
    bool Function()? isAndroid,
  })  : _plugin = plugin ?? DeviceInfoPlugin(),
        _readSocModel = readSocModel ?? AndroidCpuInfoChannel.socModel,
        _readProcCpuInfo =
            readProcCpuInfo ?? (() => File('/proc/cpuinfo').readAsString()),
        _isAndroid = isAndroid == null ? Platform.isAndroid : isAndroid();

  final DeviceInfoPlugin _plugin;
  final Future<String?> Function() _readSocModel;
  final Future<String> Function() _readProcCpuInfo;
  final bool _isAndroid;

  static const _retryAfter = Duration(seconds: 30);
  static final _socId = RegExp(r'\b(SM\d{4}|MT\d{4})\b', caseSensitive: false);

  AndroidDeviceInfo? _cachedInfo;
  String? _cachedBrand;
  Future<String?>? _pending;
  DateTime? _lastAttempt;

  /// Devuelve un nombre útil de CPU, o `null` si la plataforma no ofrece
  /// ningún dato fiable.
  Future<String?> resolve({String? ffiBrand}) async {
    final fromFfi = _accepted(ffiBrand);
    if (fromFfi != null) return fromFfi;
    if (!_isAndroid) return null;

    final pending = _pending;
    if (pending != null) return pending;

    final now = DateTime.now();
    if (_cachedBrand != null) return _cachedBrand;
    if (_lastAttempt != null &&
        now.difference(_lastAttempt!) < _retryAfter) {
      return null;
    }

    final future = _resolveAndroid();
    _pending = future;
    try {
      final result = await future;
      _cachedBrand = result;
      _lastAttempt = DateTime.now();
      return result;
    } finally {
      _pending = null;
    }
  }

  Future<String?> _resolveAndroid() async {
    // En GKI 2.0 esta propiedad es la fuente más fiable en Xiaomi/Qualcomm.
    final soc = _accepted(await _safeSocModel());
    final socName = _best(soc);
    if (socName != null) return socName;

    final procInfo = await _safeProcCpuInfo();
    final info = await _safeDeviceInfo();

    final candidates = <String?>[
      _fromProcCpuInfo(procInfo, 'Hardware'),
      _fromProcCpuInfo(procInfo, 'Processor'),
      _fromProcCpuInfo(procInfo, 'model name'),
      info?.hardware,
      info?.board,
    ];

    String? best;
    var bestScore = 0;
    for (final candidate in candidates) {
      final value = _accepted(candidate);
      if (value == null) continue;
      final score = _score(value);
      if (score > bestScore) {
        bestScore = score;
        best = _normalize(value);
      }
    }
    // Un modelo como "POCO F7" no es un procesador: se descarta.
    return bestScore >= 5 ? best : null;
  }

  Future<String?> _safeSocModel() async {
    try {
      return await _readSocModel();
    } catch (_) {
      return null;
    }
  }

  Future<String> _safeProcCpuInfo() async {
    try {
      return await _readProcCpuInfo();
    } catch (_) {
      return '';
    }
  }

  Future<AndroidDeviceInfo?> _safeDeviceInfo() async {
    if (_cachedInfo != null) return _cachedInfo;
    try {
      _cachedInfo = await _plugin.androidInfo;
    } catch (_) {
      // Se continúa con las demás fuentes disponibles.
    }
    return _cachedInfo;
  }

  String? _fromProcCpuInfo(String contents, String key) {
    for (final line in contents.split(RegExp(r'\r?\n'))) {
      final separator = line.indexOf(':');
      if (separator <= 0) continue;
      final lineKey = line.substring(0, separator).trim().toLowerCase();
      if (lineKey == key.toLowerCase()) {
        return line.substring(separator + 1).trim();
      }
    }
    return null;
  }

  String? _accepted(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    const discarded = <String>{
      'unknown',
      'unknown cpu',
      'desconocido',
      'n/a',
      'na',
      'none',
      'generic',
      'qcom',
      'qualcomm',
      'android',
      'linux',
      'sun',
    };
    if (discarded.contains(lower)) return null;
    if (lower.startsWith('aarch64 processor') ||
        lower.startsWith('processor rev') ||
        lower.contains('implementer')) {
      return null;
    }
    return trimmed;
  }

  /// Devuelve el nombre comercial solo cuando la cadena contiene un ID de
  /// SoC inequívoco. Un simple nombre de fabricante no debe impedir que se
  /// consulten las demás fuentes.
  String? _best(String? value) {
    final accepted = _accepted(value);
    if (accepted == null) return null;
    if (_score(accepted) < 10) return null;
    return _normalize(accepted);
  }

  int _score(String value) {
    final upper = value.toUpperCase();
    if (_socId.hasMatch(upper)) return 10;
    const markers = <String>[
      'SNAPDRAGON',
      'DIMENSITY',
      'QUALCOMM',
      'MEDIATEK',
      'EXYNOS',
      'TENSOR',
      'KIRIN',
    ];
    if (markers.any(upper.contains)) return 7;
    return 0;
  }

  /// Convierte identificadores de SoC reales en su nombre comercial
  /// conocido. Si no hay correspondencia fiable se conserva el valor real.
  String _normalize(String value) {
    // Solo se traducen IDs explícitos del SoC. Los codenames de plataforma
    // son ambiguos y pueden corresponder a varios chipsets.
    const socNames = <String, String>{
      'sm8750': 'Qualcomm Snapdragon 8 Elite (SM8750)',
      'sm8735': 'Qualcomm Snapdragon 8s Gen 4 (SM8735)',
      'sm8650': 'Qualcomm Snapdragon 8 Gen 3 (SM8650)',
      'sm8550': 'Qualcomm Snapdragon 8 Gen 2 (SM8550)',
      'sm8450': 'Qualcomm Snapdragon 8 Gen 1 (SM8450)',
      'sm8350': 'Qualcomm Snapdragon 888 (SM8350)',
      'mt6991': 'MediaTek Dimensity 9400 (MT6991)',
      'mt6989': 'MediaTek Dimensity 9300 (MT6989)',
      'mt6985': 'MediaTek Dimensity 9200 (MT6985)',
      'mt6983': 'MediaTek Dimensity 9000 (MT6983)',
    };

    final lower = value.toLowerCase();
    final direct = socNames[lower];
    if (direct != null) return direct;

    final id = _socId.firstMatch(value)?.group(1);
    if (id == null) return value;
    return socNames[id.toLowerCase()] ?? value;
  }
}
