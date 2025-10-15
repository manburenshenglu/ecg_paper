import 'dart:math' as math;

/// Units of ECG samples provided to the widget.
enum EcgUnits {
  /// Millivolts (mV).
  mV,

  /// Volts (V).
  V,

  /// The unit cannot be determined from the data.
  unknown,
}

/// Guess whether incoming samples are in Volt or milliVolt by magnitude.
///
/// Returns [EcgUnits.V] if values look like volt-scale, [EcgUnits.mV] if
/// they are in a plausible millivolt range, otherwise [EcgUnits.unknown].
EcgUnits guessUnits(List<double> samples) {
  if (samples.isEmpty) return EcgUnits.unknown;
  double maxAbs = 0;
  for (final v in samples) {
    final a = v.abs();
    if (a > maxAbs) maxAbs = a;
  }
  // Typical ECG amplitude: ~±1 mV (≈ 0.001 V).
  if (maxAbs < 0.02) return EcgUnits.V; // looks like Volt-scale values
  if (maxAbs <= 10) return EcgUnits.mV; // plausible mV range
  return EcgUnits.unknown;
}

/// Ensure samples are in millivolts; if they look like volts, convert to mV.
List<double> ensureMilliVolt(List<double> samples) {
  switch (guessUnits(samples)) {
    case EcgUnits.V:
      return samples.map((v) => v * 1000.0).toList(growable: false);
    default:
      return samples;
  }
}

/// Linearly resample a sequence to [fsDst] over [seconds].
///
/// [samples] are taken at [fsSrc] Hz and returned at [fsDst] Hz,
/// clamping to the first/last sample when interpolation falls out of range.
List<double> resampleLinear(
    List<double> samples,
    double fsSrc,
    double fsDst,
    double seconds,
    ) {
  if (samples.isEmpty || fsSrc <= 0 || fsDst <= 0 || seconds <= 0) {
    return samples;
  }
  final nOut = (fsDst * seconds).round();
  final out = List<double>.filled(nOut, 0.0, growable: false);
  for (int i = 0; i < nOut; i++) {
    final t = i / fsDst;
    final x = t * fsSrc;
    final j = x.floor();
    final a = x - j;
    if (j <= 0) {
      out[i] = samples.first;
    } else if (j + 1 >= samples.length) {
      out[i] = samples.last;
    } else {
      out[i] = samples[j] * (1 - a) + samples[j + 1] * a;
    }
  }
  return out;
}

/// Min/Max bucket decimation that preserves the amplitude envelope.
///
/// Returns at most ~2×[target] points (min & max per bucket) ordered by time.
List<double> decimateMinMax(List<double> s, int target) {
  if (s.length <= target || target <= 0) return List<double>.from(s);
  final bucketSize = s.length / target;
  final out = <double>[];
  double start = 0.0;
  while (start < s.length) {
    final end = math.min(s.length.toDouble(), start + bucketSize);
    final i0 = start.floor();
    final i1 = math.max(i0 + 1, end.ceil());
    double minV = s[i0];
    double maxV = s[i0];
    int minI = i0;
    int maxI = i0;
    for (int i = i0; i < i1; i++) {
      final v = s[i];
      if (v < minV) { minV = v; minI = i; }
      if (v > maxV) { maxV = v; maxI = i; }
    }
    if (minI < maxI) {
      out..add(minV)..add(maxV);
    } else if (maxI < minI) {
      out..add(maxV)..add(minV);
    } else {
      out.add(s[i0]);
    }
    start = end;
  }
  return out;
}

/// Clamp [x] to the inclusive range [[min], [max]].
///
/// Returns [min] if [x] is below [min], [max] if [x] is above [max],
/// otherwise returns [x] unchanged.
double clamp(double x, double min, double max) =>
    math.max(min, math.min(max, x));