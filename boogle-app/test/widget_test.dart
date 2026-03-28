import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/main.dart';

void main() {
  testWidgets('App initializes without crashing', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const LetrixaApp());
    
    // Just pump once to verify it builds
    await tester.pump();
    
    // Verify app widget exists
    expect(find.byType(LetrixaApp), findsOneWidget);
  });
}