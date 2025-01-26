import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/models/student.dart';

import 'package:swe2/main.dart' as app;
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/internship/internship_student/internship_status_student.dart';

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

    testWidgets('Student applies to an internship successfully',
        (tester) async {
      await tester.pumpWidget(MyApp(
        user: null,
      ));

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

      //ensure the home page is visible
      await tester.pumpAndSettle();
      expect(find.byType(StudentHomePage), findsOneWidget);

      //flag if CVcollection found
      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.byKey(const Key("status_check"));

        //check if found "CVcollection"
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "CVcollection",
                orElse: () => throw Exception(),
              );
          found = true;
        } catch (_) {
          //continue scrolling
          await tester.drag(
              find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }

      //reason printed if found == false
      expect(found, isTrue, reason: 'CVcollection not found after scrolling');

      //InternshipTile containing CVcollection
      final elementWithCVcollection = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('CVcollection'),
      );

      //tap on the internship
      expect(elementWithCVcollection, findsAny);
      await tester.tap(elementWithCVcollection.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(find.byType(InternshipDetailPage), findsOneWidget);
      
      //take some data from the internship so that to verify that
      //also the company received the email
      final companyNameFinder = find.byKey(const Key('company_name'));
      expect(companyNameFinder, findsOneWidget);
      //get the actual name
      final Text companyNameWidget = tester.widget<Text>(companyNameFinder);
      final String companyName = companyNameWidget.data!.split(': ')[1];

      //handle if retire from previous tests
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
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      // Confirm successful application
      await Future.delayed(Duration(seconds: 4));
      expect(find.text('You applied for this internship!'), findsOneWidget);

      final editIcon = find.byIcon(Icons.arrow_back);
      await tester.tap(editIcon);
      await tester.pumpAndSettle();

      var menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      var notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      //find the first "Application Submitted" text widget
      final notificationButtonSubmitted =
          find.text('Application Submitted').first;
      expect(notificationButtonSubmitted, findsOneWidget);

      // Tap on the "Application Submitted" widget
      await tester.tap(notificationButtonSubmitted);
      await tester.pumpAndSettle();

      // Find the "close" button
      final close = find.text('Close');
      expect(close, findsOneWidget);

      //tap on the "close" button
      await tester.tap(close);
      await tester.pumpAndSettle();

      //find the trash bin icon
      final bin = find.byKey(Key("delete all"));
      expect(bin, findsOneWidget);

      //tap on the trash bin icon
      await tester.tap(bin);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 4));

      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final notificationIcon2 = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon2);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      //DON'T find the first "Application Submitted" text widget
      expect(find.text('New Application Received'), findsNothing);

      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      await tester.enterText(emailField, companyName + '@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.pumpAndSettle();
      expect(find.byType(CompanyHomePage), findsOneWidget);

      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      //find the first "New Application Received" text widget
      final notificationApplication =
          find.text('New Application Received').first;
      expect(notificationApplication, findsOneWidget);
        });
  });
}
