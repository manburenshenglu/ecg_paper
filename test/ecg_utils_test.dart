import 'package:flutter_test/flutter_test.dart';
import 'package:ecg_paper/ecg_paper.dart';

void main() {
  test('guessUnits detects Volt vs mV', () {
    expect(guessUnits([0.001, -0.0015]), EcgUnits.V);   // ~1 mV in Volt
    expect(guessUnits([1.2, -0.8]), EcgUnits.mV);       // in mV
  });

  test('ensureMilliVolt converts when needed', () {
    final out = ensureMilliVolt([0.001, -0.002]);
    expect(out[0], closeTo(1.0, 1e-9));
    expect(out[1], closeTo(-2.0, 1e-9));
  });

  test('resampleLinear length', () {
    final src = List<double>.generate(10, (i) => i.toDouble());
    final out = resampleLinear(src, 10, 20, 0.5); // 0.5s -> 10 samples
    expect(out.length, 10);
  });
}