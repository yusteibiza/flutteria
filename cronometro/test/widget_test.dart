import 'package:cronometro/main.dart';
import 'package:cronometro/timing_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _press(WidgetTester tester, String label) async {
  final matches = find.text(label);
  if (matches.evaluate().isEmpty) {
    await tester.scrollUntilVisible(matches, 100);
  }
  final button = matches.last;
  if (button.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(button);
    await tester.pump();
  }
  await tester.tap(button);
  await tester.pump();
}

void main() {
  testWidgets('registra parciales y totales, pausa y reinicia', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var elapsed = Duration.zero;
    await tester.pumpWidget(
      CronometroApp(session: TimingSession(elapsed: () => elapsed)),
    );

    await _press(tester, 'Iniciar');
    elapsed = const Duration(milliseconds: 1250);
    await _press(tester, 'Lapso');
    elapsed = const Duration(seconds: 3);
    await _press(tester, 'Lapso');

    expect(find.text('Lapsos · 2'), findsOneWidget);
    expect(find.text('Parcial 00:00:01.75'), findsOneWidget);
    expect(find.text('Total 00:00:03.00'), findsOneWidget);
    await _press(tester, 'Pausar');
    elapsed = const Duration(seconds: 10);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:00:03'), findsOneWidget);
    await _press(tester, 'Continuar');
    elapsed = const Duration(seconds: 11);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('00:00:04'), findsOneWidget);
    await _press(tester, 'Reiniciar');
    expect(find.text('Lapsos · 0'), findsOneWidget);
    expect(find.text('00:00:00'), findsOneWidget);
  });

  testWidgets('valida la duración personalizada en una pantalla pequeña', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const CronometroApp());

    await _press(tester, 'Cuenta atrás');
    await _press(tester, 'Personalizar');
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), '60');
    await _press(tester, 'Guardar');
    expect(find.textContaining('entre 0 y 59'), findsOneWidget);
    await tester.enterText(fields.at(1), '0');
    await _press(tester, 'Guardar');
    expect(find.textContaining('mayor que cero'), findsOneWidget);
    await tester.enterText(fields.at(2), '9');
    await _press(tester, 'Guardar');
    await tester.pumpAndSettle();
    expect(find.text('00:00:09'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('avisa al vencer aunque esté visible el cronómetro', (
    tester,
  ) async {
    var elapsed = Duration.zero;
    final session = TimingSession(elapsed: () => elapsed);
    session.configureCountdown(const Duration(seconds: 10));
    await tester.pumpWidget(CronometroApp(session: session));

    await _press(tester, 'Cuenta atrás');
    await _press(tester, 'Iniciar');
    elapsed = const Duration(milliseconds: 9100);
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('00:00:01'), findsOneWidget);
    await _press(tester, 'Cronómetro');
    elapsed += const Duration(seconds: 2);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Cuenta atrás: tiempo agotado'), findsOneWidget);
    await _press(tester, 'Cuenta atrás: tiempo agotado');
    expect(find.text('Tiempo agotado'), findsOneWidget);
    expect(find.text('00:00:00'), findsOneWidget);
    await _press(tester, 'Reiniciar');
    expect(find.text('00:00:10'), findsOneWidget);
  });

  testWidgets('pausar justo al vencer no reinicia la cuenta atrás', (
    tester,
  ) async {
    var elapsed = Duration.zero;
    final session = TimingSession(elapsed: () => elapsed);
    session.configureCountdown(const Duration(seconds: 1));
    await tester.pumpWidget(CronometroApp(session: session));
    await _press(tester, 'Cuenta atrás');
    await _press(tester, 'Iniciar');

    elapsed = const Duration(seconds: 1);
    await _press(tester, 'Pausar');
    expect(find.text('Tiempo agotado'), findsOneWidget);
    expect(session.countdownRunning, isFalse);
  });
}
