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
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for internship CV collection company interaction
  group('internship CV collection company interaction', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship creation', (tester) async {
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
      await tester.enterText(find.byType(TextFormField).at(2), 'Software Development');
      await tester.pumpAndSettle();
    });
  });
}
