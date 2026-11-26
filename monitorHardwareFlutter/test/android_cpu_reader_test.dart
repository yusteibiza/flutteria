import 'package:flutter_test/flutter_test.dart';
import 'package:hardware_monitor/src/android_cpu_reader.dart';

void main() {
  test('mide carga global y de la app sin contar guest dos veces', () {
    final samples = AndroidCpuSamples();
    expect(
      samples.update(
        stat: 'cpu 100 10 20 300 5 0 0 0 2 0',
        process: (elapsedMs: 1000, cpuMs: 30),
      ),
      (system: null, app: null),
    );
    expect(
      samples.update(
        stat: 'cpu 120 10 30 360 15 0 0 0 12 0',
        process: (elapsedMs: 3000, cpuMs: 40),
      ),
      (system: 30.0, app: 0.5),
    );
  });

  test('distingue CPU global bloqueada de un 0 % real de la app', () {
    final samples = AndroidCpuSamples();
    samples.update(stat: null, process: (elapsedMs: 1000, cpuMs: 20));
    expect(samples.update(stat: null, process: (elapsedMs: 2000, cpuMs: 20)), (
      system: null,
      app: 0.0,
    ));
    expect(samples.update(stat: null, process: (elapsedMs: 3000, cpuMs: 40)), (
      system: null,
      app: 2.0,
    ));
    expect(samples.update(stat: null, process: null), (
      system: null,
      app: null,
    ));
  });

  test('descarta una ventana si retrocede la espera de E/S', () {
    final samples = AndroidCpuSamples();
    samples.update(stat: 'cpu 100 0 0 80 20', process: null);
    expect(samples.update(stat: 'cpu 120 0 0 100 0', process: null), (
      system: null,
      app: null,
    ));
  });
}
