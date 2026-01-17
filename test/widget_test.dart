import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noise_alert_pro/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const NoiseAlertProApp());

    // Verify app launches without errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
