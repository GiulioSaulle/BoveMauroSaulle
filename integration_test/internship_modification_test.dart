import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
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

      //scroll the list until the desired internship is found
      final internshipTitle = find.text('Internship Title');
      expect(internshipTitle, findsOneWidget);
      expect(internshipTitle.evaluate().first.widget.toString(), contains('CVcollection'));

      //tap on the internship
      await tester.tap(internshipTitle);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(find.byType(CompanyInternshipStatus), findsOneWidget);

      //description
      final description = find.byType(TextFormField).at(1);
      expect(description, 'This is a test description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      final editIcon = find.byIcon(Icons.edit);
      await tester.tap(editIcon);
      await tester.pumpAndSettle();

      expect(find.byType(EditInternshipPage), findsOneWidget);

      final titleField = find.byType(TextFormField).at(0);
      final descriptionField = find.byType(TextFormField).at(1);
      final applicationDomainField = find.byType(TextFormField).at(2);

      //update description
      await tester.enterText(descriptionField, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //update application domain
      await tester.enterText(applicationDomainField, 'Updated Application Domain');
      await Future.delayed(Duration(seconds: 1));

      //scroll down
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -500),);
      await Future.delayed(Duration(seconds: 2));

      //tap Update Internship
      final updateButton = find.widgetWithText(ElevatedButton, 'Update Internship');
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();

      //description
      final descriptionUpdated = find.byType(TextFormField).at(1);
      expect(descriptionUpdated, 'Updated description for the internship.');
      await Future.delayed(Duration(seconds: 1));

      //re set correctly the db

    });
  });
}