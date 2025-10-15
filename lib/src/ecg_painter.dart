import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ecg_scrollable.dart';

/// Internal painter for ECG trace and grid.
/// date: 2025/10/15 14:59
/// author: jxie
class EcgPainter extends CustomPainter {
  /// Creates an ECG painter for drawing ECG trace and grid.
  EcgPainter({
    required this.samples,
    required this.sampleRateHz,
    required this.durationSeconds,
    required this.style,
    required this.pxPerMmXFixed,
    this.secondLabel = 's',
  });

  /// The ECG voltage samples in millivolts (mV).
  final List<double> samples;

  /// The sampling rate of the ECG data in hertz (Hz).
  final double sampleRateHz;

  /// The total duration of the ECG segment to display, in seconds.
  final double durationSeconds;

  /// The visual style configuration for ECG rendering.
  final EcgStyle style;

  /// The fixed horizontal pixel-to-millimeter conversion ratio.
  final double pxPerMmXFixed;

  /// The label text to display for each second tick (e.g. "s" or "秒").
  ///
  /// Default is `"s"`.
  final String secondLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Reserve bottom for second ticks.
    final bottomExtra = style.showSecondTicks ? 16.0 : 0.0;

    final plotRect = Rect.fromLTWH(
      rect.left + style.padding.left,
      rect.top + style.padding.top,
      math.max(0, rect.width - style.padding.horizontal),
      math.max(0, rect.height - style.padding.vertical - bottomExtra),
    );
    if (plotRect.isEmpty) return;

    final pxPerMmX = pxPerMmXFixed;

    // Vertical scaling.
    double yRangeMv;
    if (style.fixedYRangeMv != null && style.fixedYRangeMv! > 0) {
      yRangeMv = style.fixedYRangeMv!;
    } else {
      double maxAbs = 2.0;
      if (samples.isNotEmpty) {
        maxAbs = samples.fold<double>(
            0.0, (prev, v) => v.abs() > prev ? v.abs() : prev);
        maxAbs = (maxAbs * 1.2).clamp(1.5, 5.0);
      }
      yRangeMv = maxAbs;
    }

    final totalMmY = yRangeMv * style.gainMmPerMv * 2;
    final pxPerMmY = plotRect.height / totalMmY;

    _drawGrid(canvas, size, pxPerMmX, pxPerMmY, plotRect);

    if (style.showSecondTicks) {
      _drawSecondTicks(canvas, plotRect, pxPerMmX);
    }

    // Baseline line
    final baselineY = plotRect.center.dy;
    final baselinePaint = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(plotRect.left, baselineY),
      Offset(plotRect.right, baselineY),
      baselinePaint,
    );

    // ECG trace
    if (samples.length >= 2) {
      final path = Path();
      final dxPerSample = (style.speedMmPerSec / sampleRateHz) * pxPerMmX;
      final maxSamples = (sampleRateHz * durationSeconds).floor();
      final count = math.min(samples.length, maxSamples);

      double x = plotRect.left;
      double yOf(double mv) => baselineY - (mv * style.gainMmPerMv) * pxPerMmY;

      path.moveTo(x, yOf(samples[0]));
      for (int i = 1; i < count; i++) {
        x += dxPerSample;
        path.lineTo(x, yOf(samples[i]));
      }

      final tracePaint = Paint()
        ..color = style.traceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = style.strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;

      canvas.save();
      canvas.clipRect(plotRect);
      canvas.drawPath(path, tracePaint);
      canvas.restore();
    }
  }

  /// Draws the ECG background grid.
  void _drawGrid(
      Canvas canvas,
      Size size,
      double pxPerMmX,
      double pxPerMmY,
      Rect plotRect,
      ) {
    final bgPaint = Paint()..color = style.backgroundColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final small = Paint()
      ..color = const Color(0xFFFFCDD2)
      ..strokeWidth = 1;
    final big = Paint()
      ..color = const Color(0xFFEF9A9A)
      ..strokeWidth = 1.2;

    // Small grid (1 mm)
    for (double x = plotRect.left;
    x <= plotRect.right + 0.5;
    x += pxPerMmX * style.gridSmallMm) {
      canvas.drawLine(
          Offset(x, plotRect.top), Offset(x, plotRect.bottom), small);
    }
    for (double y = plotRect.top;
    y <= plotRect.bottom + 0.5;
    y += pxPerMmY * style.gridSmallMm) {
      canvas.drawLine(
          Offset(plotRect.left, y), Offset(plotRect.right, y), small);
    }

    // Big grid (every gridBigStep small grids)
    final bigStepPxX = pxPerMmX * style.gridSmallMm * style.gridBigStep;
    final bigStepPxY = pxPerMmY * style.gridSmallMm * style.gridBigStep;
    for (double x = plotRect.left; x <= plotRect.right + 0.5; x += bigStepPxX) {
      canvas.drawLine(Offset(x, plotRect.top), Offset(x, plotRect.bottom), big);
    }
    for (double y = plotRect.top; y <= plotRect.bottom + 0.5; y += bigStepPxY) {
      canvas.drawLine(Offset(plotRect.left, y), Offset(plotRect.right, y), big);
    }
  }

  /// Draws second tick marks and time labels at the bottom of the grid.
  void _drawSecondTicks(Canvas canvas, Rect plotRect, double pxPerMmX) {
    final pxPerSec = pxPerMmX * style.speedMmPerSec;
    final seconds = durationSeconds.floor();

    final tickPaint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 1;

    for (int s = 0; s <= seconds; s++) {
      final x = plotRect.left + s * pxPerSec;
      canvas.drawLine(Offset(x, plotRect.bottom),
          Offset(x, plotRect.bottom + 6), tickPaint);

      // 👇 Use the configurable label
      final tp = TextPainter(
        text: TextSpan(text: '$s$secondLabel', style: style.captionTextStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, plotRect.bottom + 8));
    }
  }

  @override
  bool shouldRepaint(covariant EcgPainter old) {
    return samples != old.samples ||
        sampleRateHz != old.sampleRateHz ||
        durationSeconds != old.durationSeconds ||
        style.speedMmPerSec != old.style.speedMmPerSec ||
        style.gainMmPerMv != old.style.gainMmPerMv ||
        style.traceColor != old.style.traceColor ||
        style.strokeWidth != old.style.strokeWidth ||
        style.padding != old.style.padding ||
        style.fixedYRangeMv != old.style.fixedYRangeMv ||
        pxPerMmXFixed != old.pxPerMmXFixed ||
        secondLabel != old.secondLabel;
  }
}