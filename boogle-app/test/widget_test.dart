import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/providers/theme_provider.dart';

void main() {
  test('ThemeProvider defaults to system mode before load', () {
    final provider = ThemeProvider();
    expect(provider.mode, ThemeMode.system);
  });

  testWidgets('Basic MaterialApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('hello'))),
    );
    expect(find.text('hello'), findsOneWidget);
  });
}
