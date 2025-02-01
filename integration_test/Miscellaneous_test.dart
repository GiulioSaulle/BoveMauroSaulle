import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/bug_report.dart';
import 'package:swe2/screens/details/university_details.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/home/university_homepage.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for various purpose
  group('miscellaneous tests', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

//test: verifies navigation to report bug page, then sends mail
    testWidgets('Navigates to bug page', (tester) async {
//load the main app
      await tester.pumpWidget(MyApp(
        user: null,
      ));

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

//go to bug page
      final menu = find.byIcon(Icons.menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

//go to bug page
      var bug = find.byIcon(Icons.bug_report);
      await tester.tap(bug);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(find.byType(BugReportPage), findsOneWidget);

      var threeCoolEngineers = find.byType(CircleAvatar);
      expect(threeCoolEngineers, findsExactly(3));
      var bugDescription = find.byType(TextField);
      await tester.enterText(bugDescription, 'this project is too cool!');
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

//tap button to send bug
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
    });

    //test: verifies navigation to company tab, then focus on one company
    testWidgets('Navigates to company tab', (tester) async {
//load the main app
      await tester.pumpWidget(MyApp(
        user: null,
      ));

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

      final internshipTab = find.byType(Tab).at(0);
      final companyTab = find.byType(Tab).at(1);
      final studentTab = find.byType(Tab).at(2);
      final universityTab = find.byType(Tab).at(3);
      await Future.delayed(Duration(seconds: 1));

      //go to university tab
      await tester.tap(universityTab);
      await tester.pumpAndSettle();

      var uni = find.textContaining("Polimi");
      var studentExample = find.textContaining("giuliosaulle@polimi.it");
      expect(uni,findsAny);
      await tester.tap(uni);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(studentExample, findsOne);
      
      //now go back
      var arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //go to student tab
      await tester.tap(studentTab);
      await tester.pumpAndSettle();
      expect(studentExample, findsOne);

      //open student detail page
      await tester.tap(studentExample);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(uni, findsOne);

      //now go back
      arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //go to company tab
      var company = find.text("Informatics");
      await tester.tap(companyTab);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
      expect(company, findsOne);

      //open student detail page
      await tester.tap(company);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
    });
  });
}
