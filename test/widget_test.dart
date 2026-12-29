import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warrantyvault/navigation/main_shell.dart';
import 'package:warrantyvault/theme/app_theme.dart';

Widget app() => MaterialApp(theme: buildAppTheme(), home: const MainShell());

void main() {
  testWidgets('Dashboard shows the empty state when nothing is saved', (tester) async {
    await tester.pumpWidget(app());
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('No purchases yet. Tap + to add your first one.'), findsOneWidget);
  });

  testWidgets('Saving an empty Add form shows validation messages', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('+ Add Purchase'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Save Purchase'), 300);
    await tester.tap(find.text('Save Purchase'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Product name is required'), -300);
    expect(find.text('Product name is required'), findsOneWidget);
    expect(find.text('Shop name is required'), findsOneWidget);
  });
}