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

      // 3. Tap on the first arrow-forward icon
      final firstArrowIcon = find.byIcon(Icons.arrow_forward_ios).first;
      expect(firstArrowIcon, findsOneWidget); // Ensure there's at least one
      await tester.tap(firstArrowIcon);
      await tester.pump();

      // 4. Open the "Internships" tab/page
      final internshipTab = find.text('Internships');
      expect(internshipTab, findsOneWidget);
      await tester.tap(internshipTab);
      await tester.pumpAndSettle();

      // 5. Tap on an "Apply" button in the internship list
      final applyButton = find.text('Apply'); // Adjust as needed
      expect(applyButton, findsWidgets); // Possibly multiple "Apply" buttons
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();

      // 6. Validate the success message
      expect(find.text('You applied for this internship!'), findsOneWidget);

      await Future.delayed(Duration(seconds: 5));

      // 7. Tap on a "Retire" button in the internship list
      final retireButton = find.text('Retire'); // Adjust as needed
      expect(retireButton, findsWidgets); // Possibly multiple "Retire" buttons
      await tester.tap(retireButton.first);
      await tester.pumpAndSettle();

      // 8. Validate the success message (or any other confirmation)
      expect(find.text('Application Deadline: '), findsOneWidget);
    });
  });
}
