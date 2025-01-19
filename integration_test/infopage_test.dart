import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/home/university_homepage.dart';
import 'package:swe2/screens/info/company_info.dart';
import 'package:swe2/screens/info/student_info.dart';
import 'package:swe2/screens/info/university_info.dart';
import 'package:swe2/screens/student_cv.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('info pages', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });
    testWidgets('Navigates through drawer of student, update biography field, go to cv modify page', (tester) async {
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

      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      final studentInfoPage = find.textContaining('Student Info');
      await tester.tap(studentInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      expect(find.byType(StudentInfo), findsOneWidget);

      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();
      final updateButton = find.byType(ElevatedButton).at(0);
      final modifyCvButton = find.byType(ElevatedButton).at(1);
      await tester.ensureVisible(updateButton);
      await tester.pumpAndSettle();

      final bioField = find.byKey(Key('bio'));
      await tester.enterText(bioField, 'hello');
      await Future.delayed(Duration(seconds: 2));


      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      //expect(find.byType(StudentInfo), findsOneWidget);
      await tester.ensureVisible(modifyCvButton);
      await tester.tap(modifyCvButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      expect(find.byType(StudentCVPage), findsOneWidget);

    });

    testWidgets('Navigates through drawer of company, update webpage field', (tester) async {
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

      final companyInfoPage = find.textContaining('Company Info');
      await tester.tap(companyInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      expect(find.byType(CompanyInfo), findsOneWidget);

      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();
      final updateButton = find.byType(ElevatedButton).at(0);
      await tester.ensureVisible(updateButton);

      final bioField = find.byKey(Key('webpage'));
      await tester.enterText(bioField, 'www.informatics.it');
      await Future.delayed(Duration(seconds: 2));

      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
    });

    testWidgets('Navigates through drawer of university, update biography field', (tester) async {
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

      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(UniversityHomePage), findsOneWidget);

      //that's the drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      final universityInfoPage = find.textContaining('University Info');
      await tester.tap(universityInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      expect(find.byType(UniversityInfo), findsOneWidget);

      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();
      final updateButton = find.byType(ElevatedButton).at(0);
      await tester.ensureVisible(updateButton);

      final bioField = find.byKey(Key('webpage'));
      await tester.enterText(bioField, 'www.polimi.it');
      await Future.delayed(Duration(seconds: 2));

      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
    });

  });
}