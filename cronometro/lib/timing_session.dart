class Lap {
  const Lap({required this.number, required this.split, required this.total});

  final int number;
  final Duration split;
  final Duration total;
}

class TimingSession {
  TimingSession({Duration Function()? elapsed})
    : _elapsed = elapsed ?? _monotonicClock();

  static const maxCountdown = Duration(hours: 99, minutes: 59, seconds: 59);

  static Duration Function() _monotonicClock() {
    final clock = Stopwatch()..start();
    return () => clock.elapsed;
  }

  final Duration Function() _elapsed;
  final List<Lap> _laps = [];
  Duration _stopwatchBeforeStart = Duration.zero;
  Duration? _stopwatchStart;

  Duration _configuredCountdown = const Duration(minutes: 5);
  Duration _countdownBeforeStart = const Duration(minutes: 5);
  Duration? _countdownDeadline;

  bool get stopwatchRunning => _stopwatchStart != null;
  bool get countdownRunning => _countdownDeadline != null;
  Duration get configuredCountdown => _configuredCountdown;
  int get lapCount => _laps.length;
  Lap lapNewestFirst(int index) => _laps[_laps.length - 1 - index];

  Duration get stopwatchElapsed {
    final start = _stopwatchStart;
    return start == null
        ? _stopwatchBeforeStart
        : _stopwatchBeforeStart + (_elapsed() - start);
  }

  Duration get countdownRemaining {
    final deadline = _countdownDeadline;
    if (deadline == null) return _countdownBeforeStart;
    final remaining = deadline - _elapsed();
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void toggleStopwatch() {
    if (stopwatchRunning) {
      _stopwatchBeforeStart = stopwatchElapsed;
      _stopwatchStart = null;
    } else {
      _stopwatchStart = _elapsed();
    }
  }

  void resetStopwatch() {
    _stopwatchStart = null;
    _stopwatchBeforeStart = Duration.zero;
    _laps.clear();
  }

  void recordLap() {
    if (!stopwatchRunning) return;
    final total = stopwatchElapsed;
    final previous = _laps.isEmpty ? Duration.zero : _laps.last.total;
    _laps.add(
      Lap(number: _laps.length + 1, split: total - previous, total: total),
    );
  }

  void configureCountdown(Duration duration) {
    if (duration <= Duration.zero || duration > maxCountdown) {
      throw ArgumentError.value(duration, 'duration');
    }
    if (duration == _configuredCountdown) return;
    _configuredCountdown = duration;
    resetCountdown();
  }

  void startCountdown() {
    if (countdownRunning) return;
    if (_countdownBeforeStart == Duration.zero) resetCountdown();
    _countdownDeadline = _elapsed() + _countdownBeforeStart;
  }

  void pauseCountdown() {
    if (!countdownRunning) return;
    final remaining = countdownRemaining;
    // An expired deadline stays pending for finishCountdownIfDue.
    if (remaining == Duration.zero) return;
    _countdownBeforeStart = remaining;
    _countdownDeadline = null;
  }

  void resetCountdown() {
    _countdownDeadline = null;
    _countdownBeforeStart = _configuredCountdown;
  }

  /// Returns true once per completion, even after skipped UI updates.
  bool finishCountdownIfDue() {
    if (!countdownRunning || countdownRemaining > Duration.zero) return false;
    _countdownDeadline = null;
    _countdownBeforeStart = Duration.zero;
    return true;
  }
}
