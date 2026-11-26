import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_monitor/main.dart';
import 'package:hardware_monitor/src/config.dart';
import 'package:hardware_monitor/src/hardware_service.dart';
import 'package:hardware_monitor/src/hardware_service_stub.dart';
import 'package:hardware_monitor/src/models.dart';
import 'package:hardware_monitor/src/ui/metric_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeHardwareService implements HardwareService {
  FakeHardwareService({HardwareSnapshot? snapshot})
    : snapshot =
          snapshot ??
          HardwareSnapshot(
            timestamp: DateTime(2026, 11, 24, 12, 30),
            cpuUsage: 42,
            cpuBrand: 'CPU de prueba',
            cpuPhysicalCores: 4,
            cpuLogicalCores: 8,
            memoryUsage: 61.2,
            memoryUsedBytes: 10 * 1024 * 1024 * 1024,
            memoryTotalBytes: 16 * 1024 * 1024 * 1024,
            diskUsage: 70,
            diskUsedBytes: 140 * 1024 * 1024 * 1024,
            diskTotalBytes: 200 * 1024 * 1024 * 1024,
            gpuUsage: 12.5,
            gpuModel: 'GPU de prueba',
            batteryLevel: 80,
            batteryState: BatteryLevelState.discharging,
            networkInBytesPerSec: 2048,
            networkOutBytesPerSec: 1024,
            realData: true,
            platform: 'prueba',
          );

  final HardwareSnapshot snapshot;

  @override
  Stream<HardwareSnapshot> watch({Duration? interval}) async* {
    yield snapshot;
  }

  @override
  Future<HardwareSnapshot> readOnce() async => snapshot;

  @override
  Future<void> setInterval(Duration interval) async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('muestra las métricas principales', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(HardwareMonitorApp(service: FakeHardwareService()));
    await tester.pumpAndSettle();

    expect(find.text('Hardware Monitor Flutter'), findsOneWidget);
    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('RAM'), findsOneWidget);
    expect(find.text('DISCO'), findsOneWidget);
    expect(find.text('RED'), findsOneWidget);
    expect(find.text('CPU de prueba'), findsOneWidget);
    expect(find.text('42.0 %'), findsOneWidget);
    expect(find.text('Lectura actualizada'), findsOneWidget);
    expect(find.text('4 físicos / 8 lógicos'), findsOneWidget);
  });

  testWidgets('las tarjetas de cada fila tienen el mismo alto', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(440, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(HardwareMonitorApp(service: FakeHardwareService()));
    await tester.pumpAndSettle();

    Rect card(String label) =>
        tester.getRect(find.widgetWithText(MetricCard, label));

    for (final (left, right) in [
      ('CPU', 'RAM'),
      ('DISCO', 'RED'),
      ('GPU', 'BATERÍA'),
    ]) {
      expect(card(left).top, card(right).top);
      expect(card(left).bottom, card(right).bottom);
      expect(card(left).right, lessThan(card(right).left));
    }
  });

  testWidgets('identifica el uso de CPU de la app en el panel y la actividad', (
    tester,
  ) async {
    await tester.pumpWidget(
      HardwareMonitorApp(
        service: FakeHardwareService(
          snapshot: HardwareSnapshot(
            timestamp: DateTime.now(),
            cpuAppUsage: .25,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('App: 0.25 %'), findsOneWidget);
    expect(find.textContaining('Global: N/D'), findsOneWidget);
    expect(find.text('CPU de la app 0.25 %'), findsOneWidget);
    expect(find.text('CPU alta'), findsNothing);
  });

  testWidgets('ocultar valores no deja fugas de métricas', (tester) async {
    await tester.pumpWidget(HardwareMonitorApp(service: FakeHardwareService()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Configuración'), findsOneWidget);
    expect(find.text('Tema'), findsOneWidget);
    expect(find.text('Según el sistema'), findsOneWidget);

    final hideValues = find.widgetWithText(SwitchListTile, 'Ocultar valores');
    await tester.ensureVisible(hideValues);
    await tester.tap(hideValues);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('•••'), findsWidgets);
    expect(find.text('42.0 %'), findsNothing);
    expect(find.text('CPU de prueba'), findsNothing);
    expect(find.text('4 físicos / 8 lógicos'), findsNothing);
    expect(find.text('GPU de prueba'), findsNothing);
    expect(find.text('16.0 GB'), findsNothing);
    expect(find.text('prueba'), findsNothing);
  });

  testWidgets('aplica el color de énfasis al guardar, pero no al cancelar', (
    tester,
  ) async {
    final config = HardwareConfig();
    await tester.pumpWidget(
      HardwareMonitorApp(service: FakeHardwareService(), config: config),
    );
    await tester.pumpAndSettle();

    Future<void> choose(String name) async {
      await tester.tap(find.byTooltip('Configuración'));
      await tester.pumpAndSettle();
      final selector = find.byType(DropdownButtonFormField<AppAccent>);
      await tester.ensureVisible(selector);
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await choose('Azul');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    await tester.pumpAndSettle();

    final appBarContext = tester.element(find.byType(AppBar));
    expect(find.textContaining('Vuelve a intentarlo'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      Theme.of(appBarContext).colorScheme.primary,
      ColorScheme.fromSeed(
        seedColor: Color(AppAccent.blue.argb),
        brightness: Theme.of(appBarContext).brightness,
      ).primary,
    );

    await choose('Rosa');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await (await SharedPreferences.getInstance()).reload();
    final reloaded = HardwareConfig();
    await reloaded.init();
    expect(reloaded.accent, AppAccent.blue);
  });

  test('la configuración persiste dispositivos y preferencias', () async {
    final config = HardwareConfig();
    await config.init();

    await config.setDevices(<String>['PC', 'Portátil']);
    await config.setActiveDevice('Portátil');
    await config.setInterval(const Duration(seconds: 5));
    await config.setHideValues(true);
    await config.setThemeMode(AppThemeMode.dark);

    // Una instancia nueva fuerza la lectura desde SharedPreferences.
    final reloaded = HardwareConfig();
    await reloaded.init();

    expect(reloaded.devices, <String>['PC', 'Portátil']);
    expect(reloaded.activeDevice, 'Portátil');
    expect(reloaded.interval, const Duration(seconds: 5));
    expect(reloaded.hideValues, isTrue);
    expect(reloaded.themeMode, AppThemeMode.dark);
  });

  test('el stub web emite una primera muestra sin inventar métricas', () async {
    final service = WebHardwareService(interval: const Duration(seconds: 5));
    final snapshot = await service.watch().first.timeout(
      const Duration(seconds: 1),
    );

    expect(snapshot.realData, isFalse);
    expect(snapshot.platform, 'web');
    expect(snapshot.errorMessage, contains('no están disponibles'));
    await service.dispose();
  });
}
