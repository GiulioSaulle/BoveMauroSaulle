import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/student_homepage.dart';



import 'package:swe2/main.dart' as app;
// If you need direct access to MyApp, you could do:
// import 'package:swe2/main.dart';

void main() {
  // Binding for integration tests
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Student Apply Integration Test', () {
    // Initialize Firebase once before all tests
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Student applies to an internship successfully', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      // 1. Log in
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'giuliosaulle@polimi.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // 2. Ensure the home page is visible
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(StudentHomePage), findsOneWidget);
      await Future.delayed(Duration(seconds: 2));

      // 3. Tap on the first CVcollection icon
      final cvCollection = find.text('CVcollection').first; // Find the text 'CVcollection'
      expect(cvCollection, findsOneWidget); // Ensure there's at least one
      await tester.tap(cvCollection);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

      // 5. Handle "Apply" or "Retire" button logic dynamically
      if (find.text('Retire').evaluate().isNotEmpty) {
        // If "Retire" button is present, handle retirement
        final retireButton = find.text('Retire'); // Adjust as needed
        expect(retireButton, findsWidgets);
        await tester.tap(retireButton.first);
        await tester.pumpAndSettle();
        await Future.delayed(Duration(seconds: 3));
      }
      // If "Apply" button is present, handle application
      final applyButton = find.text('Apply'); // Adjust as needed
      expect(applyButton, findsWidgets);
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();

      // Confirm successful application
      await Future.delayed(Duration(seconds: 5));
      expect(find.text('You applied for this internship!'), findsOneWidget);

      final editIcon = find.byIcon(Icons.arrow_back);
      await tester.tap(editIcon);
      await tester.pumpAndSettle();

      final menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      // Find the first "Application Submitted" text widget
      final notificationButtonSubmitted = find.text('Application Submitted').first;
      expect(notificationButtonSubmitted, findsOneWidget); // Ensure only one widget is found

      // Tap on the "Application Submitted" widget
      await tester.tap(notificationButtonSubmitted);
      await tester.pumpAndSettle();

      // Find the "close" button
      final close = find.text('Close');
      expect(close, findsOneWidget); // Ensure only one widget is found

      // Tap on the "close" button
      await tester.tap(close);
      await tester.pumpAndSettle();

      // Find the trash bin icon
      final bin = find.byIcon(Icons.delete);
      expect(bin, findsOneWidget); // Ensure only one widget is found

      // Tap on the trash bin icon
      await tester.tap(bin);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 7));

    });
  });
}
