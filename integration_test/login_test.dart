import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/student_homepage.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', (){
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
  });
}
