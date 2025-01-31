import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for internship creation
  group('internship creation', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Create new internship setting pseudo/random values', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter login credentials
      await tester.enterText(emailField, 'informatics@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));

      //simulate tapping the login button
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //wait for the company homepage to load
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);

      //that's the drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      //navigate to the create internship page
      final createInternshipPage = find.textContaining('Create Internship');
      await tester.tap(createInternshipPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the create internship page is loaded
      expect(find.byType(CreateInternshipPage), findsOneWidget);

      //fill out the internship form
      await tester.enterText(find.byType(TextFormField).at(0), 'Internship Title');
      await tester.enterText(find.byType(TextFormField).at(1), 'This is a test description for the internship.');
      await tester.enterText(find.byType(TextFormField).at(2), 'Software Development');
      await tester.pumpAndSettle();

      //add tasks to the internship
      final taskField = find.byType(TextFormField).at(3);
      final addTaskButton = find.byType(IconButton).at(0);

      //add the first task
      await tester.enterText(taskField, 'Develop API');
      await tester.tap(addTaskButton);
      await tester.pumpAndSettle();

      //add the second task
      await tester.enterText(taskField, 'Implement UI components');
      await tester.tap(addTaskButton);
      await tester.pumpAndSettle();

      //scroll down to make additional fields visible
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -50),);
      await Future.delayed(Duration(seconds: 2));

      //locates the “Starting Date” field in the page,
      //ensures it is visible, simulates a click on it,
      //and waits for the page to load
      final startingDateTile = find.textContaining('Starting Date');
      await tester.ensureVisible(startingDateTile);
      await tester.tap(startingDateTile);
      await tester.pumpAndSettle();

      //navigate to the correct month for the starting date
      final nextMonthButtonStart = find.byTooltip('Next month');
      while (!find.textContaining('February 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonStart);
        await tester.pumpAndSettle();
      }

      //select the correct starting day
      final february28 = find.text('28');
      await tester.tap(february28);
      await tester.pumpAndSettle();

      //confirm the selected starting date
      final okButton1 = find.text('OK');
      await tester.tap(okButton1);
      await tester.pumpAndSettle();

      //select ending date
      final endingDateTile = find.textContaining('Ending Date');
      await tester.tap(endingDateTile);
      await tester.pumpAndSettle();

      //navigate to the correct month for the ending date
      final nextMonthButtonEnd = find.byTooltip('Next month');
      while (!find.textContaining('June 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonEnd);
        await tester.pumpAndSettle();
      }

      //select the correct ending day
      final june28 = find.text('28');
      await tester.tap(june28);
      await tester.pumpAndSettle();

      //confirm the selected ending date
      final okButton2 = find.text('OK');
      await tester.tap(okButton2);
      await tester.pumpAndSettle();

      //set CV collection deadline
      final cvDeadlineTile = find.textContaining('CV Collection Deadline');
      await tester.tap(cvDeadlineTile);
      await tester.pumpAndSettle();

      //navigate to the correct month for the CV collection deadline
      final nextMonthButtonCvColl = find.byTooltip('Next month');
      while (!find.textContaining('February 2025').evaluate().isNotEmpty) {
        await tester.tap(nextMonthButtonCvColl);
        await tester.pumpAndSettle();
      }

      //select the correct day for the CV collection deadline
      final febraury2 = find.text('2');
      await tester.tap(febraury2);
      await tester.pumpAndSettle();

      //confirm the selected CV collection deadline
      final okButton3 = find.text('OK');
      await tester.tap(okButton3);
      await tester.pumpAndSettle();

      //scroll down to access additional fields
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -50),);

      //enable "Is Paid" and enter payment amount
      final isPaidCheckbox = find.textContaining('Is Paid');
      await tester.tap(isPaidCheckbox);
      await tester.pumpAndSettle();

      //scroll down to access payment amount
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      final paymentField = find.byKey(Key('amount'));
      await tester.enterText(paymentField, '2000');
      await tester.pumpAndSettle();

      //select mentorship and health insurance options
      await tester.tap(find.textContaining('Provides Mentorship'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Health Insurance'));
      await tester.pumpAndSettle();

      //scroll down to the bottom of the form
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -300),);
      await Future.delayed(Duration(seconds: 2));

      //unfocus any active input fields
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      //submit the internship form
      final createButton = find.byType(ElevatedButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      //CLEAN UP STEP: from now on we find the newly added internship and we verify we can
      //delete it (since it is in the CV collection). According to RASD and DD this is possible
      //and this lets us also clean up the db in order to avoid having a milion copies of the
      //same mock up internship if this test is run multiple times.
      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipOngoingFinder = find.text("Internship Title"); // name of the newly added Internship
        // We do not consider the case in which tester add another internship at informatics with the same
        // name but seems a bit excessive.
        try {
          InternshipOngoingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Internship Title",
            orElse: () => throw Exception(),
          );
          found = true;
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      final element= find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('Internship Title'),
      );

      expect(element, findsAny);
      await tester.tap(element.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      //after having found the newly added internship we delete it.
      final delete = find.byIcon(Icons.delete);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final delete2 = find.text('Delete');
      await tester.tap(delete2);
      await tester.pumpAndSettle();

    });
  });
}
