import 'package:flutter/material.dart';

import 'ecg_painter.dart';
import 'ecg_utils.dart';

/// A horizontally scrollable ECG “paper” widget.
class EcgScrollableWidget extends StatelessWidget {
  const EcgScrollableWidget({
    super.key,
    required this.samples,
    required this.sampleRateHz,
    this.durationSeconds = 30,
    this.style = const EcgStyle(),
    this.autoDetectUnits = true,
    this.enableDecimation = true,
    this.maxPoints,
    this.scrollToEndOnBuild = false,
  });

  /// ECG samples; **mV** recommended.
  final List<double> samples;

  /// The sampling rate of the ECG data in hertz (Hz).
  ///
  /// Determines how many voltage samples are captured per second.
  final double sampleRateHz;

  /// The total duration of the ECG segment in seconds.
  ///
  /// Used to define how much time of ECG data is drawn or processed.
  final double durationSeconds;

  /// The visual and scaling configuration used to render the ECG.
  ///
  /// Includes color, grid spacing, gain, and display speed.
  final EcgStyle style;

  /// Whether to automatically detect the input sample units.
  ///
  /// When `true`, the painter or processor will analyze the sample magnitudes
  /// to determine whether the input is in volts (V) or millivolts (mV).
  final bool autoDetectUnits;

  /// Enable min/max envelope decimation for performance.
  final bool enableDecimation;

  /// Optional hard cap for total points after decimation.
  final int? maxPoints;

  /// Whether the ECG view should automatically scroll to the end when built.
  ///
  /// If `true`, the widget will jump to the most recent part of the ECG trace
  /// immediately after the initial layout is completed.
  final bool scrollToEndOnBuild;

  @override
  Widget build(BuildContext context) {
    final pxPerMmX = style.smallGridPx;
    final width = style.speedMmPerSec * durationSeconds * pxPerMmX;

    // Units handling & slicing to window length.
    final data = autoDetectUnits ? ensureMilliVolt(samples) : samples;
    final maxSamples = (sampleRateHz * durationSeconds).floor();
    List<double> sliced =
        data.length > maxSamples ? data.sublist(0, maxSamples) : data;

    // Decimation to roughly pixel width to avoid overdraw.
    if (enableDecimation && sliced.length > width) {
      final target = maxPoints ?? width.toInt();
      sliced = decimateMinMax(sliced, target);
    }

    final painter = EcgPainter(
      samples: sliced,
      sampleRateHz: sampleRateHz,
      durationSeconds: durationSeconds,
      style: style,
      pxPerMmXFixed: pxPerMmX,
    );

    final child =
        CustomPaint(size: Size(width, style.height), painter: painter);

    final sc = ScrollController();
    if (scrollToEndOnBuild) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (sc.hasClients) sc.jumpTo(sc.position.maxScrollExtent);
      });
    }

    return SizedBox(
      height: style.height,
      child: SingleChildScrollView(
        controller: sc,
        scrollDirection: Axis.horizontal,
        child: child,
      ),
    );
  }
}

/// Style configuration for ECG rendering.
///
/// Defines the visual appearance and scaling parameters for the ECG grid,
/// trace, and layout. This includes speed, gain, grid size, colors,
/// padding, and tick label styles.
/// date：2025/10/15 14:59
/// author：jxie
class EcgStyle {
  const EcgStyle({
    this.speedMmPerSec = 25,
    this.gainMmPerMv = 10,
    this.gridSmallMm = 1,
    this.gridBigStep = 5,
    this.smallGridPx = 6,
    this.height = 180,
    this.traceColor = const Color(0xFFE53935),
    this.backgroundColor = Colors.white,
    this.padding = const EdgeInsets.all(8),
    this.strokeWidth = 2.0,
    this.showSecondTicks = true,
    this.captionTextStyle =
        const TextStyle(fontSize: 10, color: Colors.black54),
    this.fixedYRangeMv,
  });

  /// Paper speed in mm/s (standard 25).
  final double speedMmPerSec;

  /// Voltage gain in mm/mV (standard 10).
  final double gainMmPerMv;

  /// Small grid spacing in mm.
  final double gridSmallMm;

  /// Number of small grids per big grid line.
  final int gridBigStep;

  /// Pixel-per-mm horizontally; increases width & grid density.
  final double smallGridPx;

  /// Overall widget height in px.
  final double height;

  /// Trace color.
  final Color traceColor;

  /// Background color.
  final Color backgroundColor;

  /// Canvas padding.
  final EdgeInsets padding;

  /// Trace stroke width.
  final double strokeWidth;

  /// Whether to draw second ticks along the bottom.
  final bool showSecondTicks;

  /// Caption text style for ticks.
  final TextStyle captionTextStyle;

  /// If set, lock vertical range to ±fixedYRangeMv (in mV). Null → auto-fit.
  final double? fixedYRangeMv;
}
