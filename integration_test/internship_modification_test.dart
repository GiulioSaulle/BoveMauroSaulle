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
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship modification', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship and modify one', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'informatics@mail.it');
      await tester.enterText(passwordField, '123456');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);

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
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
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
      final statusPageFinder = find.byType(CompanyInternshipStatus);
      expect(statusPageFinder, findsOneWidget);
      //retrieve the internshipId from the widget
      final statusPageWidget = tester.widget<CompanyInternshipStatus>(statusPageFinder);
      final internshipId = statusPageWidget.internship.id;

      //description
      //always in same position, charged from header
      var description = find.byType(Text).at(8);
      var descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, 'This is a test description for the internship.');
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      final editIcon = find.byIcon(Icons.edit);
      await tester.tap(editIcon.at(0));
      await tester.pumpAndSettle();

      expect(find.byType(EditInternshipPage), findsOneWidget);

      final descriptionField = find.byType(TextFormField).at(1);
      final applicationDomainField = find.byType(TextFormField).at(2);

      //update description
      await tester.enterText(descriptionField, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //update application domain
      await tester.enterText(applicationDomainField, 'Updated Application Domain');
      await Future.delayed(Duration(seconds: 1));

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -700),);
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));

      //tap Update Internship
      final updateButton = find.widgetWithText(ElevatedButton, 'Update Internship');
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      //description
      description = find.byType(Text).at(8);
      descriptionWidget = tester.widget<Text>(description);
      expect(descriptionWidget.data, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //reset correctly the db
      await FirebaseFirestore.instance
          .collection('internships')
          .doc(internshipId)
          .update({'description': 'This is a test description for the internship.'});
    });
  });
}