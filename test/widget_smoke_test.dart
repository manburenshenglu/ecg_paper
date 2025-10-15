import 'package:ecg_paper/ecg_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EcgScrollableWidget builds', (tester) async {
    final samples = List<double>.filled(512 * 3, 1.0); // 3s flat 1 mV
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EcgScrollableWidget(
            samples: samples,
            sampleRateHz: 512,
            durationSeconds: 3,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EcgScrollableWidget), findsOneWidget);
  });
}