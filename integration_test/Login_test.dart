import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/home/university_homepage.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for successful login cases
  group('login tests successful', (){
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    //test: verifies navigation to StudentHomePage upon successful login as a student
    testWidgets('Navigates to StudentHomePage when authenticated as a student',
            (tester) async {
          //load the main app
          await tester.pumpWidget(MyApp(user: null,));

          //find email and password text fields and the login button
          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          //enter student credentials
          await tester.enterText(emailField, 'giuliosaulle@polimi.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.ensureVisible(loginButton);

          //simulate tapping the login button
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify navigation to StudentHomePage
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(StudentHomePage), findsOneWidget);
        });

    //test: verifies navigation to CompanyHomePage upon successful login as a company
    testWidgets('Navigates to CompanyHomePage when authenticated as a company',
            (tester) async {
          //load the main app
          await tester.pumpWidget(MyApp(user: null,));

          //find email and password text fields and the login button
          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          //enter company credentials
          await tester.enterText(emailField, 'informatics@mail.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.ensureVisible(loginButton);

          //simulate tapping the login button
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify navigation to CompanyHomePage
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(CompanyHomePage), findsOneWidget);
        });

    //test: verifies navigation to UniversityHomePage upon successful login as a university
    testWidgets('Navigates to UniversityHomePage when authenticated as a university',
            (tester) async {
          //load the main app
          await tester.pumpWidget(MyApp(user: null,));

          //find email and password text fields and the login button
          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          //enter university credentials
          await tester.enterText(emailField, 'polimi@mail.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.ensureVisible(loginButton);

          //simulate tapping the login button
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify navigation to UniversityHomePage
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(UniversityHomePage), findsOneWidget);
        });

    //test: verifies error messages for wrong credentials
    testWidgets('wrong credential', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'polimi@mail.it');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));


      await tester.enterText(passwordField, '123');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));
      await tester.pumpAndSettle();


      FocusManager.instance.primaryFocus?.unfocus();
      //simulate tapping the login button with wrong password
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //unfocus any active input fields like keyboard
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 7));

      //verify the error message for an unexpected error
      expect(find.textContaining('Incorrect email or password provided.'), findsOneWidget);
    });

    testWidgets('email badly formatted', (tester) async {
      await tester.pumpWidget(MyApp(user: null));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'polimimail.it');
      await tester.enterText(passwordField, '123456'); // Add valid password
      await tester.pump();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(loginButton);
      await tester.pumpAndSettle(); // Wait for async actions

      await Future.delayed(Duration(seconds: 5));
      // Verify exact error message
      expect(find.text('The email address is badly formatted.'), findsOneWidget);
    });



  });
}
