// Basic smoke test that verifies the app theme builds and renders.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dropchat/theme.dart';

void main() {
  testWidgets('App theme builds and renders a MaterialApp', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: const Scaffold(body: Center(child: Text('DropChat'))),
      ),
    );

    expect(find.text('DropChat'), findsOneWidget);
  });
}