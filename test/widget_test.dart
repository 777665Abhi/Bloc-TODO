// This is a basic Flutter widget test for the Todo App.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bloc_setup/main.dart';

void main() {
  testWidgets('Todo App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TodoApp());

    // Verify that the splash screen is displayed.
    expect(find.text('Todo App'), findsOneWidget);
    expect(find.text('Manage your tasks efficiently'), findsOneWidget);
    expect(find.byIcon(Icons.checklist_rtl), findsOneWidget);

    // Fast forward the timer to avoid pending timer issues
    await tester.pump(const Duration(seconds: 4));
  });
}
