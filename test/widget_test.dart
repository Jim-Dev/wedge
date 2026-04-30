// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use WidgetTester which
// comes with the flutter_test package. For example, you can send tap and scroll
// gestures.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wenge/main.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WengeApp());

    // Verify the app builds without errors.
    expect(find.byType(WengeApp), findsOneWidget);
  });
}
