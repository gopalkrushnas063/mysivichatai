import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mysivichatai/main.dart' as app;


void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    testWidgets('Complete chat flow test', (WidgetTester tester) async {
      await tester.pumpWidget(const app.MyApp());
      await tester.pumpAndSettle();

      // Verify home screen loads
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('Chat History'), findsOneWidget);

      // Switch to chat history tab
      await tester.tap(find.text('Chat History'));
      await tester.pumpAndSettle();

      // Switch back to users tab
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      // Tap on a user to open chat
      await tester.tap(find.text('Alice Johnson').first);
      await tester.pumpAndSettle();

      // Verify chat screen opens
      expect(find.text('Alice Johnson'), findsOneWidget);
      expect(find.text('Online'), findsOneWidget);

      // Type and send a message
      await tester.enterText(
        find.byType(TextField),
        'Hello Alice!',
      );
      await tester.pump();
      
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify message appears
      expect(find.text('Hello Alice!'), findsOneWidget);

      // Go back to home
      await tester.pageBack();
      await tester.pumpAndSettle();
    });
  });
}