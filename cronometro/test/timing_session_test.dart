import 'package:cronometro/timing_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la cuenta atrás conserva el tiempo al pausar y vence una sola vez', () {
    var elapsed = Duration.zero;
    const duration = Duration(seconds: 5);
    final session = TimingSession(elapsed: () => elapsed);
    session.configureCountdown(duration);
    session.startCountdown();

    elapsed += const Duration(milliseconds: 2300);
    session.pauseCountdown();
    session.configureCountdown(duration);
    elapsed += const Duration(minutes: 1);
    expect(session.countdownRemaining, const Duration(milliseconds: 2700));
    expect(session.finishCountdownIfDue(), isFalse);

    session.startCountdown();
    elapsed += const Duration(milliseconds: 2699);
    expect(session.finishCountdownIfDue(), isFalse);
    elapsed += const Duration(milliseconds: 2000);
    expect(session.finishCountdownIfDue(), isTrue);
    expect(session.finishCountdownIfDue(), isFalse);
    expect(session.countdownRunning, isFalse);
    expect(session.countdownRemaining, Duration.zero);

    session.startCountdown();
    expect(session.countdownRemaining, duration);
  });
}
