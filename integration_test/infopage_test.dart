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
  //initialize the binding for integration tests
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for info pages
  group('info pages', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    //test for navigating the student drawer, updating biography field, and accessing the cv modification page
    testWidgets('Navigates through drawer of student, update biography field, go to cv modify page', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter login credentials
      await tester.enterText(emailField, 'giuliosaulle@polimi.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));

      //simulate tapping the login button
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //wait for the student homepage to load
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(StudentHomePage), findsOneWidget);

      //that's the drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      //navigate to the student info page
      final studentInfoPage = find.textContaining('Student Info');
      await tester.tap(studentInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the student info page is loaded
      expect(find.byType(StudentInfo), findsOneWidget);

      //scroll down to make the update and modify buttons visible
      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();

      //find and edit the biography field
      final updateButton = find.byType(ElevatedButton).at(0);
      final modifyCvButton = find.byType(ElevatedButton).at(1);
      await tester.ensureVisible(updateButton);
      await tester.pumpAndSettle();

      final bioField = find.byKey(Key('bio'));
      await tester.enterText(bioField, 'hello');
      await Future.delayed(Duration(seconds: 2));

      //save the biography changes
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //unfocus any active input fields
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      //navigate to the cv modification page
      await tester.ensureVisible(modifyCvButton);
      await tester.tap(modifyCvButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the cv modification page is loaded
      expect(find.byType(StudentCVPage), findsOneWidget);
    });

    //test for navigating the company drawer and updating the webpage field
    testWidgets('Navigates through drawer of company, update webpage field', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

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

      //navigate to the company info page
      final companyInfoPage = find.textContaining('Company Info');
      await tester.tap(companyInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the company info page is loaded
      expect(find.byType(CompanyInfo), findsOneWidget);

      //scroll down to access the update button
      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();

      //edit the webpage field
      final updateButton = find.byType(ElevatedButton).at(0);
      await tester.ensureVisible(updateButton);

      final bioField = find.byKey(Key('webpage'));
      await tester.enterText(bioField, 'www.informatics.it');
      await Future.delayed(Duration(seconds: 2));

      //save the webpage changes
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
    });

    //test for navigating the university drawer and updating the biography field
    testWidgets('Navigates through drawer of university, update biography field', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter login credentials
      await tester.enterText(emailField, 'polimi@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));

      //simulate tapping the login button
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //wait for the university homepage to load
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(UniversityHomePage), findsOneWidget);

      //that's the drawer
      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      //navigate to the university info page
      final universityInfoPage = find.textContaining('University Info');
      await tester.tap(universityInfoPage);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the university info page is loaded
      expect(find.byType(UniversityInfo), findsOneWidget);

      //scroll down to access the update button
      await tester.drag(
        find.byType(MaterialApp),
        const Offset(0.0, -300),
      );
      await tester.pumpAndSettle();

      //edit the biography field
      final updateButton = find.byType(ElevatedButton).at(0);
      await tester.ensureVisible(updateButton);

      final bioField = find.byKey(Key('webpage'));
      await tester.enterText(bioField, 'www.polimi.it');
      await Future.delayed(Duration(seconds: 2));

      //save the biography changes
      await tester.ensureVisible(updateButton);
      await tester.tap(updateButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
    });
  });
}
