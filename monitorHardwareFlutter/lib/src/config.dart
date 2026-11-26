import 'package:shared_preferences/shared_preferences.dart';

/// Tema visual seleccionado por el usuario.
enum AppThemeMode {
  system,
  light,
  dark;

  String get storageValue => name;

  static AppThemeMode fromStorage(String? value) {
    return AppThemeMode.values.firstWhere(
      (mode) => mode.storageValue == value,
      orElse: () => AppThemeMode.system,
    );
  }
}

/// Paleta de énfasis para los temas claro y oscuro.
enum AppAccent {
  purple('Morado', 0xFF673AB7),
  blue('Azul', 0xFF1565C0),
  teal('Verde azulado', 0xFF00796B),
  orange('Naranja', 0xFFBF5000),
  rose('Rosa', 0xFFC2185B);

  const AppAccent(this.label, this.argb);

  final String label;
  final int argb;

  static AppAccent fromStorage(String? value) {
    return values.firstWhere(
      (accent) => accent.name == value,
      orElse: () => purple,
    );
  }
}

/// Preferencias persistentes de la aplicación.
///
/// Todas las operaciones son asíncronas porque SharedPreferences es una API
/// de plataforma; la UI las inicializa una sola vez en `init()`.
class HardwareConfig {
  HardwareConfig({this._preferences});

  static const _kDeviceName = 'device_name';
  static const _kDevices = 'devices';
  static const _kActiveDevice = 'active_device';
  static const _kIntervalSeconds = 'interval_seconds';
  static const _kHideValues = 'hide_values';
  static const _kHighBatteryMode = 'high_battery_mode';
  static const _kLocked = 'locked';
  static const _kThemeMode = 'theme_mode';
  static const _kAccent = 'accent';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  /// Carga las preferencias. Debe llamarse antes de leerlas en la UI.
  Future<void> init() async {
    await _prefs;
  }

  String get deviceName =>
      _preferences?.getString(_kDeviceName) ?? 'Este dispositivo';

  Future<void> setDeviceName(String value) async {
    final prefs = await _prefs;
    await prefs.setString(
      _kDeviceName,
      value.trim().isEmpty ? 'Este dispositivo' : value.trim(),
    );
  }

  List<String> get devices {
    final stored = _preferences?.getStringList(_kDevices);
    if (stored == null || stored.isEmpty) return <String>['Este dispositivo'];
    return List<String>.from(stored);
  }

  Future<void> setDevices(List<String> values) async {
    final prefs = await _prefs;
    final unique = <String>{for (final value in values) value.trim()}.toList();
    await prefs.setStringList(
      _kDevices,
      unique.isEmpty ? ['Este dispositivo'] : unique,
    );
  }

  String get activeDevice =>
      _preferences?.getString(_kActiveDevice) ?? deviceName;

  Future<void> setActiveDevice(String value) async {
    final prefs = await _prefs;
    await prefs.setString(_kActiveDevice, value);
  }

  Duration get interval =>
      Duration(seconds: _preferences?.getInt(_kIntervalSeconds) ?? 2);

  Future<void> setInterval(Duration value) async {
    final prefs = await _prefs;
    await prefs.setInt(_kIntervalSeconds, value.inSeconds);
  }

  bool get hideValues => _preferences?.getBool(_kHideValues) ?? false;

  Future<void> setHideValues(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_kHideValues, value);
  }

  bool get highBatteryMode => _preferences?.getBool(_kHighBatteryMode) ?? false;

  Future<void> setHighBatteryMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_kHighBatteryMode, value);
  }

  bool get locked => _preferences?.getBool(_kLocked) ?? false;

  Future<void> setLocked(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_kLocked, value);
  }

  AppThemeMode get themeMode =>
      AppThemeMode.fromStorage(_preferences?.getString(_kThemeMode));

  Future<void> setThemeMode(AppThemeMode value) async {
    final prefs = await _prefs;
    await prefs.setString(_kThemeMode, value.storageValue);
  }

  AppAccent get accent =>
      AppAccent.fromStorage(_preferences?.getString(_kAccent));

  Future<void> setAccent(AppAccent value) async {
    final prefs = await _prefs;
    if (!await prefs.setString(_kAccent, value.name)) {
      await prefs.reload();
      throw StateError('No se pudo guardar el color de énfasis.');
    }
  }
}
