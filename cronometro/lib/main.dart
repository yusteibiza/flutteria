import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'timing_session.dart';

void main() => runApp(const CronometroApp());

const _background = Color(0xFF101418);
const _surface = Color(0xFF1B232A);
const _mint = Color(0xFF92F5D0);
const _muted = Color(0xFFAAB8C1);
const _tabular = [FontFeature.tabularFigures()];

class CronometroApp extends StatelessWidget {
  const CronometroApp({super.key, this.session});

  final TimingSession? session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cronómetro',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _mint,
          brightness: Brightness.dark,
          surface: _surface,
        ).copyWith(primary: _mint),
        scaffoldBackgroundColor: _background,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ),
      home: _TimingPage(session: session),
    );
  }
}

enum _Mode { stopwatch, countdown }

class _TimingPage extends StatefulWidget {
  const _TimingPage({this.session});

  final TimingSession? session;

  @override
  State<_TimingPage> createState() => _TimingPageState();
}

class _TimingPageState extends State<_TimingPage> with WidgetsBindingObserver {
  late final _session = widget.session ?? TimingSession();
  _Mode _mode = _Mode.stopwatch;
  Timer? _ticker;

  bool get _isStopwatch => _mode == _Mode.stopwatch;
  bool get _active => _session.stopwatchRunning || _session.countdownRunning;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  void _handleCountdownCompletion() {
    if (_session.finishCountdownIfDue()) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
  }

  void _tick() {
    final wasCountingDown = _session.countdownRunning;
    _handleCountdownCompletion();
    final visibleTimerRunning = _isStopwatch
        ? _session.stopwatchRunning
        : _session.countdownRunning;
    if (visibleTimerRunning || wasCountingDown != _session.countdownRunning) {
      setState(() {});
    }
    _syncTicker();
  }

  void _syncTicker() {
    if (_active) {
      _ticker ??= Timer.periodic(
        const Duration(milliseconds: 32),
        (_) => _tick(),
      );
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  void _change(VoidCallback action) {
    setState(() {
      action();
      _handleCountdownCompletion();
    });
    _syncTicker();
  }

  Future<void> _editDuration() async {
    final selected = await showDialog<Duration>(
      context: context,
      builder: (_) => _DurationDialog(initial: _session.configuredCountdown),
    );
    if (mounted && selected != null) {
      _change(() => _session.configureCountdown(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _session.stopwatchElapsed;
    final remaining = _session.countdownRemaining;
    final finished = !_session.countdownRunning && remaining == Duration.zero;
    final running = _isStopwatch
        ? _session.stopwatchRunning
        : _session.countdownRunning;
    final paused =
        !running &&
        (_isStopwatch
            ? elapsed > Duration.zero
            : !finished && remaining < _session.configuredCountdown);
    final status = switch ((running, paused, !_isStopwatch && finished)) {
      (true, _, _) => 'En marcha',
      (_, true, _) => 'En pausa',
      (_, _, true) => 'Tiempo agotado',
      _ => 'Listo',
    };
    final primaryAction = switch ((_mode, running)) {
      (_Mode.stopwatch, _) => _session.toggleStopwatch,
      (_Mode.countdown, true) => _session.pauseCountdown,
      (_Mode.countdown, false) => _session.startCountdown,
    };

    return Scaffold(
      bottomNavigationBar: _isStopwatch && finished
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Semantics(
                liveRegion: true,
                child: Center(
                  heightFactor: 1,
                  child: TextButton.icon(
                    onPressed: () => _change(() => _mode = _Mode.countdown),
                    icon: const Icon(Icons.hourglass_disabled),
                    label: const Text('Cuenta atrás: tiempo agotado'),
                  ),
                ),
              ),
            )
          : null,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [Color(0xFF20332F), _background],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: CustomScrollView(
                key: PageStorageKey(_mode),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _PageHeader(),
                          const SizedBox(height: 20),
                          SegmentedButton<_Mode>(
                            segments: const [
                              ButtonSegment(
                                value: _Mode.stopwatch,
                                label: Text(
                                  'Cronómetro',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              ButtonSegment(
                                value: _Mode.countdown,
                                label: Text(
                                  'Cuenta atrás',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                            selected: {_mode},
                            showSelectedIcon: false,
                            onSelectionChanged: (selection) =>
                                _change(() => _mode = selection.single),
                          ),
                          const SizedBox(height: 16),
                          _TimerFace(
                            status: status,
                            running: running,
                            finished: !_isStopwatch && finished,
                            time: _isStopwatch
                                ? _formatTime(elapsed)
                                : _formatTime(remaining, roundUp: true),
                            fraction: _isStopwatch
                                ? (elapsed.inMilliseconds % 60000) / 60000
                                : remaining.inMicroseconds /
                                      _session
                                          .configuredCountdown
                                          .inMicroseconds,
                            hundredths: _isStopwatch
                                ? _twoDigits(
                                    (elapsed.inMilliseconds ~/ 10) % 100,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _change(primaryAction),
                                icon: Icon(
                                  running ? Icons.pause : Icons.play_arrow,
                                ),
                                label: Text(
                                  running
                                      ? 'Pausar'
                                      : paused
                                      ? 'Continuar'
                                      : 'Iniciar',
                                ),
                              ),
                              if (_isStopwatch)
                                OutlinedButton.icon(
                                  onPressed: running
                                      ? () => _change(_session.recordLap)
                                      : null,
                                  icon: const Icon(Icons.flag_outlined),
                                  label: const Text('Lapso'),
                                ),
                              OutlinedButton.icon(
                                onPressed: () => _change(
                                  _isStopwatch
                                      ? _session.resetStopwatch
                                      : _session.resetCountdown,
                                ),
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Reiniciar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isStopwatch)
                    ..._lapSlivers()
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      sliver: SliverToBoxAdapter(
                        child: _CountdownSettings(
                          enabled: !running,
                          duration: _session.configuredCountdown,
                          onEdit: _editDuration,
                          onPreset: (duration) => _change(
                            () => _session.configureCountdown(duration),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _lapSlivers() {
    final count = _session.lapCount;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        sliver: SliverToBoxAdapter(
          child: Text(
            'Lapsos · $count',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      if (count == 0)
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Inicia el cronómetro y pulsa «Lapso» para marcar un parcial.',
              style: TextStyle(color: _muted),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.builder(
            itemCount: count,
            itemBuilder: (context, index) =>
                _LapRow(_session.lapNewestFirst(index)),
          ),
        ),
    ];
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _mint.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.timer_outlined, color: _mint),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Cronómetro',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _TimerFace extends StatelessWidget {
  const _TimerFace({
    required this.status,
    required this.running,
    required this.finished,
    required this.time,
    required this.fraction,
    this.hundredths,
  });

  final String status;
  final bool running;
  final bool finished;
  final String time;
  final double fraction;
  final String? hundredths;

  @override
  Widget build(BuildContext context) {
    final color = finished ? const Color(0xFFFFC885) : _mint;
    return Card(
      margin: EdgeInsets.zero,
      color: _surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: TextStyle(color: running || finished ? color : _muted),
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 244),
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(
                      child: CircularProgressIndicator(
                        value: fraction,
                        color: color,
                        backgroundColor: const Color(0xFF36464A),
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.82,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                time,
                                style: const TextStyle(
                                  fontFeatures: _tabular,
                                  fontSize: 41,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (hundredths case final value?)
                                Text(
                                  '.$value',
                                  style: const TextStyle(
                                    color: _mint,
                                    fontFeatures: _tabular,
                                    fontSize: 21,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LapRow extends StatelessWidget {
  const _LapRow(this.lap);

  final Lap lap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _surface,
      margin: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 4,
          children: [
            Text('Lapso ${lap.number}', style: const TextStyle(color: _mint)),
            Text(
              'Parcial ${_formatLap(lap.split)}',
              style: const TextStyle(fontFeatures: _tabular),
            ),
            Text(
              'Total ${_formatLap(lap.total)}',
              style: const TextStyle(color: _muted, fontFeatures: _tabular),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownSettings extends StatelessWidget {
  const _CountdownSettings({
    required this.enabled,
    required this.duration,
    required this.onEdit,
    required this.onPreset,
  });

  final bool enabled;
  final Duration duration;
  final VoidCallback onEdit;
  final ValueChanged<Duration> onPreset;

  static const _presets = [1, 5, 10, 25];

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _surface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Duración · ${_formatTime(duration)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final minutes in _presets)
                  ChoiceChip(
                    label: Text('$minutes min'),
                    selected: duration == Duration(minutes: minutes),
                    onSelected: enabled
                        ? (selected) {
                            if (selected) onPreset(Duration(minutes: minutes));
                          }
                        : null,
                  ),
                TextButton.icon(
                  onPressed: enabled ? onEdit : null,
                  icon: const Icon(Icons.tune),
                  label: const Text('Personalizar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationDialog extends StatefulWidget {
  const _DurationDialog({required this.initial});

  final Duration initial;

  @override
  State<_DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<_DurationDialog> {
  late final _hours = TextEditingController(
    text: _twoDigits(widget.initial.inHours),
  );
  late final _minutes = TextEditingController(
    text: _twoDigits(widget.initial.inMinutes % 60),
  );
  late final _seconds = TextEditingController(
    text: _twoDigits(widget.initial.inSeconds % 60),
  );
  String? _error;

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _save() {
    final hours = int.tryParse(_hours.text) ?? 0;
    final minutes = int.tryParse(_minutes.text) ?? 0;
    final seconds = int.tryParse(_seconds.text) ?? 0;
    final duration = Duration(hours: hours, minutes: minutes, seconds: seconds);
    final error = switch ((minutes, seconds, duration)) {
      (> 59, _, _) ||
      (_, > 59, _) => 'Los minutos y segundos deben estar entre 0 y 59.',
      (_, _, Duration.zero) => 'Introduce una duración mayor que cero.',
      _ => null,
    };
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(duration);
  }

  Widget _field(String label, TextEditingController controller) {
    return SizedBox(
      width: 92,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
        selectAllOnFocus: true,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(2),
        ],
        onSubmitted: (_) => _save(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Duración personalizada'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _field('Horas', _hours),
              _field('Minutos', _minutes),
              _field('Segundos', _seconds),
            ],
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

String _formatTime(Duration duration, {bool roundUp = false}) {
  final seconds = roundUp
      ? (duration.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
            Duration.microsecondsPerSecond
      : duration.inSeconds;
  return '${_twoDigits(seconds ~/ 3600)}:'
      '${_twoDigits((seconds ~/ 60) % 60)}:'
      '${_twoDigits(seconds % 60)}';
}

String _formatLap(Duration duration) =>
    '${_formatTime(duration)}.${_twoDigits((duration.inMilliseconds ~/ 10) % 100)}';
