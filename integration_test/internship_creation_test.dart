import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship creation', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship creation', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'informatics@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);

      //that's the drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      final createInternshipPage = find.textContaining('Create Internship');
      await tester.tap(createInternshipPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      expect(find.byType(CreateInternshipPage), findsOneWidget);


      //fill out the form
      await tester.enterText(find.byType(TextFormField).at(0), 'Internship Title');
      await tester.enterText(find.byType(TextFormField).at(1), 'This is a test description for the internship.');
      await tester.enterText(find.byType(TextFormField).at(2), 'Software Development');
      await tester.pumpAndSettle();

      //add tasks
      final taskField = find.byType(TextFormField).at(3);
      final addTaskButton = find.byType(IconButton).at(0);

      //add task
      await tester.enterText(taskField, 'Develop API');
      await tester.tap(addTaskButton);
      await tester.pumpAndSettle();

      //add another task
      await tester.enterText(taskField, 'Implement UI components');
      await tester.tap(addTaskButton);
      await tester.pumpAndSettle();

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -50),);
      await Future.delayed(Duration(seconds: 2));


      //dates are hardcoded for automation purposes:
      //the server is in production, so if the cv collection is too early it can
      //lead to an update in his status
      //select starting date
      final startingDateTile = find.textContaining('Starting Date');
      await tester.ensureVisible(startingDateTile);
      await tester.tap(startingDateTile);
      await tester.pumpAndSettle();

      //navigate to the correct month
      final nextMonthButtonStart = find.byTooltip('Next month');
      while (!find.textContaining('February 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonStart);
        await tester.pumpAndSettle();
      }

      //select the correct day
      final february28 = find.text('28');
      await tester.tap(february28);
      await tester.pumpAndSettle();

      //confirm selection
      final okButton1 = find.text('OK');
      await tester.tap(okButton1);
      await tester.pumpAndSettle();

      //select ending date
      final endingDateTile = find.textContaining('Ending Date');
      await tester.tap(endingDateTile);
      await tester.pumpAndSettle();

      //navigate to the correct month
      final nextMonthButtonEnd = find.byTooltip('Next month');
      while (!find.textContaining('June 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonEnd);
        await tester.pumpAndSettle();
      }

      //select the correct day
      final june28 = find.text('28');
      await tester.tap(february28);
      await tester.pumpAndSettle();

      //confirm selection
      final okButton2 = find.text('OK');
      await tester.tap(okButton2);
      await tester.pumpAndSettle();

      //set CV collection deadline
      //date: 2 febraury 2025
      final cvDeadlineTile = find.textContaining('CV Collection Deadline');
      await tester.tap(cvDeadlineTile);
      await tester.pumpAndSettle();

      //navigate to the correct month
      final nextMonthButtonCvColl = find.byTooltip('Next month');
      while (!find.textContaining('February 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonCvColl);
        await tester.pumpAndSettle();
      }

      //select the correct day
      final febraury2 = find.text('2');
      await tester.tap(febraury2);
      await tester.pumpAndSettle();

      //confirm selection
      final okButton3 = find.text('OK');
      await tester.tap(okButton3);
      await tester.pumpAndSettle();

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -50),);

      //enable "Is Paid" and enter payment amount
      final isPaidCheckbox = find.textContaining('Is Paid');
      await tester.tap(isPaidCheckbox);
      await tester.pumpAndSettle();

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      final paymentField = find.byKey(Key('amount'));
      await tester.enterText(paymentField, '2000');
      await tester.pumpAndSettle();

      //select mentorship
      await tester.tap(find.textContaining('Provides Mentorship'));
      await tester.pumpAndSettle();

      //scroll down
      //await tester.drag(find.byType(MaterialApp), const Offset(0.0, -50),);

      //select health insurance
      await tester.tap(find.textContaining('Health Insurance'));
      await tester.pumpAndSettle();

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -300),);
      await Future.delayed(Duration(seconds: 2));

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      //submit the internship form
      final createButton = find.byType(ElevatedButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      //verify successful submission by snackbar
      //expect(find.text('Internship created successfully!'), findsOneWidget);
    });

  });
}