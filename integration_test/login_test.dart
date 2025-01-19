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
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('login tests successful', (){
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });
    testWidgets('Navigates to StudentHomePage when authenticated as a student',
            (tester) async {
          await tester.pumpWidget(MyApp(user: null,));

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

          // Launch the app
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(StudentHomePage), findsOneWidget);
        });

    testWidgets('Navigates to CompanyHomePage when authenticated as a company',
            (tester) async {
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

          // Launch the app
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(CompanyHomePage), findsOneWidget);
        });

    testWidgets('Navigates to UniversityHomePage when authenticated as a university',
            (tester) async {
          await tester.pumpWidget(MyApp(user: null,));

          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          await tester.enterText(emailField, 'polimi@mail.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.ensureVisible(loginButton);

          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          // Launch the app
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(UniversityHomePage), findsOneWidget);
        });

    /*
    testWidgets('error messages', (tester) async {
          await tester.pumpWidget(MyApp(user: null,));

          //scroll down
          await tester.drag(find.byType(TextField).at(0), const Offset(0.0, -600));

          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          await Future.delayed(Duration(seconds: 3));
          await tester.tap(loginButton);
          await Future.delayed(Duration(seconds: 2));


          expect(find.textContaining('The email address is badly formatted'), findsOneWidget);

          await tester.enterText(emailField, 'giuliosaulle@polimi.it');
          await tester.enterText(passwordField, ' ');
          await Future.delayed(Duration(seconds: 2));

          expect(find.textContaining('A non-empty password must be provided'), findsOneWidget);

          await tester.enterText(emailField, 'giuliosaulle@polimi.it');
          await tester.enterText(passwordField, '123');
          await Future.delayed(Duration(seconds: 2));

          expect(find.textContaining('The supplied auth credential is incorrect, malformed or has expired.'), findsOneWidget);
    });
     */
    testWidgets('error messages', (tester) async {await tester.pumpWidget(MyApp(user: null,));

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.tap(loginButton);
      await Future.delayed(Duration(seconds: 2));


      expect(find.textContaining('An unexpected error occurred: Please try again.'), findsOneWidget);
    });

  });
}
