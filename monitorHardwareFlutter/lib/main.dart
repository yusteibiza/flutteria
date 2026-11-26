import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'src/config.dart';
import 'src/hardware_service.dart';
import 'src/ui/dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cargar el tema antes del primer frame evita un flash del tema del sistema.
  final config = HardwareConfig();
  await config.init();
  runApp(HardwareMonitorApp(config: config));
}

/// Aplicación de monitoreo de hardware.
class HardwareMonitorApp extends StatefulWidget {
  const HardwareMonitorApp({super.key, this.service, this.config});

  /// Permite inyectar un servicio falso en pruebas o demostraciones.
  final HardwareService? service;

  /// Permite inyectar preferencias ya inicializadas en pruebas.
  final HardwareConfig? config;

  @override
  State<HardwareMonitorApp> createState() => _HardwareMonitorAppState();
}

class _HardwareMonitorAppState extends State<HardwareMonitorApp> {
  late final HardwareConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.config ?? HardwareConfig();
    unawaited(_initConfig());
  }

  Future<void> _initConfig() async {
    await _config.init();
    if (mounted) setState(() {});
  }

  ThemeMode _themeMode() {
    switch (_config.themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(_config.accent.argb);
    return MaterialApp(
      title: 'Hardware Monitor Flutter',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HardwareDashboard(
        service: widget.service,
        config: _config,
        onSettingsSaved: _initConfig,
      ),
    );
  }
}
