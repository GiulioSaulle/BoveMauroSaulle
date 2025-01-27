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

      //flag if CVcollection found
      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      //scroll through internships to find one with "CVcollection" status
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
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }

      //reason printed if found == false
      expect(found, isTrue, reason: 'CVcollection not found after scrolling');

      //find the internship tile containing "CVcollection"
      final elementWithCVcollection = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('CVcollection'),
      );

      //tap on the internship tile
      expect(elementWithCVcollection, findsAny);
      await tester.tap(elementWithCVcollection.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the internship status page is loaded
      final statusPageFinder = find.byType(CompanyInternshipStatus);
      expect(statusPageFinder, findsOneWidget);

      //retrieve the internshipId from the widget
      final statusPageWidget = tester.widget<CompanyInternshipStatus>(statusPageFinder);
      final internshipId = statusPageWidget.internship.id;

      //verify the description field
      var description = find.byType(Text).at(8);
      var descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, 'This is a test description for the internship.');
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

      //tap the update internship button
      final updateButton = find.widgetWithText(ElevatedButton, 'Update Internship');
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      //verify the updated description
      description = find.byType(Text).at(8);
      descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //reset the database to the original state
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .update({'description': 'This is a test description for the internship.'});
    });
  });
}
