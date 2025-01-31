import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';
import 'package:swe2/screens/internship/internship_company/internship_edit.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for internship modification
  group('internship modification', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship and modify one', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter login credentials
      await tester.enterText(emailField, 'informatics@mail.it');
      await tester.enterText(passwordField, '123456');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //wait for the company homepage to load
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);

      // SECTION DEDICATED TO TEST FILTERING OPTION AND THAT THEY DON'T THROW RANDOM
      // ERRORS IF USED.
      // Find the switch by key or text (preferably use a key)
      final switchFinder = find.byKey(Key('mySwitch'));

      // Ensure the switch exists
      expect(switchFinder, findsOneWidget);

      // Tap the switch twice
      await tester.tap(switchFinder);
      await tester.pumpAndSettle(); // Wait for animations

      await tester.tap(switchFinder);
      await tester.pumpAndSettle(); // Wait for animations

      final sortbyFinder = find.byKey(Key('sortBy'));
      await tester.tap(sortbyFinder);
      await tester.pumpAndSettle();

      final EndingFirstOption = find.textContaining('Ending First');
      await Future.delayed(Duration(seconds: 1));
      await tester.tap(EndingFirstOption);
      await tester.pumpAndSettle();

      await tester.tap(sortbyFinder);
      await tester.pumpAndSettle();

      final FirstToBegin = find.textContaining('First to Begin');
      await Future.delayed(Duration(seconds: 1));
      await tester.tap(FirstToBegin);
      await tester.pumpAndSettle();

      //NOW WE CONTINUE WITH MAIN TEST
      // search for the internship test called "InternshipCVcollection".
      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipCVcollection= find.text("InternshipCVcollection");

        try {
          InternshipCVcollection.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipCVcollection",
            orElse: () => throw Exception(),
          );
          found = true; // Fixed variable name from 'found' to 'found2'
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      final element= find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipCVcollection'),
      );

      // tap on that internship
      expect(element, findsAny);
      await tester.tap(element.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      //verify the internship status page is loaded
      final statusPageFinder = find.byType(CompanyInternshipStatus);
      expect(statusPageFinder, findsOneWidget);

      //retrieve the internshipId from the widget (although technically we already have it)
      final statusPageWidget = tester.widget<CompanyInternshipStatus>(statusPageFinder);
      final internshipId = statusPageWidget.internship.id;

      //verify the description field
      //verifying it's our internship that we added for testing purpose.
      var description = find.byType(Text).at(7);
      print(description);
      var descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, "This is an important internship for testing please do not modify it");
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      //tap the edit icon to modify the internship
      final editIcon = find.byIcon(Icons.edit);
      await tester.tap(editIcon.at(0));
      await tester.pumpAndSettle();

      //verify the edit internship page is loaded
      expect(find.byType(EditInternshipPage), findsOneWidget);

      //find fields for description and application domain
      final descriptionField = find.byType(TextFormField).at(1);
      final applicationDomainField = find.byType(TextFormField).at(2);

      //update the internship description
      await tester.enterText(descriptionField, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //update the application domain
      await tester.enterText(applicationDomainField, 'Updated Application Domain');
      await Future.delayed(Duration(seconds: 1));

      //scroll down to access the update button
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -700),);
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -2000),);
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));

      //tap the update internship button
      final updateButton = find.widgetWithText(ElevatedButton, 'Update Internship');
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      //verify the updated description
      description = find.byType(Text).at(7);
      descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //reset the database to the original state
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .update({'description': "This is an important internship for testing please do not modify it"});
    });
  });
}
