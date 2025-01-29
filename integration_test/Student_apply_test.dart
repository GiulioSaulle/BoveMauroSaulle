import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/models/company.dart';
import 'package:swe2/models/student.dart';

import 'package:swe2/main.dart' as app;
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/internship/internship_student/internship_status_student.dart';

//initialize the integration test binding
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for student applying to an internship
  group('Student Apply Integration Test', () {
    //initialize Firebase before running all tests
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    //test: verify that a student can successfully apply to an internship
    testWidgets('Student applies to an internship successfully',
            (tester) async {
          //load the main application
          await tester.pumpWidget(MyApp(
            user: null,
          ));

          //log in as a student
          final emailField = find.byType(TextField).at(0);
          final passwordField = find.byType(TextField).at(1);
          final loginButton = find.byType(ElevatedButton);

          //enter email and password
          await tester.enterText(emailField, 'giuliosaulle@polimi.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));
          await tester.ensureVisible(loginButton);
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify that the home page is displayed
          await tester.pumpAndSettle();
          expect(find.byType(StudentHomePage), findsOneWidget);

          //search for an internship with "CVcollection" status
          bool found = false;

          //limit the number of scroll attempts
          const maxScrollAttempts = 20;
          int scrollAttempts = 0;

          while (!found && scrollAttempts < maxScrollAttempts) {
            final statusWidgets = find.byKey(const Key("status_check"));

            //check if "CVcollection" is present
            try {
              statusWidgets.evaluate().firstWhere(
                    (element) => (element.widget as Text).data == "CVcollection",
                orElse: () => throw Exception(),
              );
              found = true;
            } catch (_) {
              //continue scrolling
              await tester.drag(
                  find.byType(Scrollable).at(0), const Offset(0, -400));
              await tester.pumpAndSettle();
              scrollAttempts++;
            }
          }

          //verify that "CVcollection" is found
          expect(found, isTrue, reason: 'CVcollection not found after scrolling');

          //find the internship tile containing "CVcollection"
          final elementWithCVcollection = find.descendant(
            of: find.byType(InternshipTile),
            matching: find.text('CVcollection'),
          );

          //select the internship
          expect(elementWithCVcollection, findsAny);
          await tester.tap(elementWithCVcollection.first);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));
          expect(find.byType(InternshipDetailPage), findsOneWidget);

          //retrieve the company name from the internship details
          final companyNameFinder = find.byKey(const Key('company_name'));
          expect(companyNameFinder, findsOneWidget);
          final Text companyNameWidget = tester.widget<Text>(companyNameFinder);
          final String companyName = companyNameWidget.data!.split(': ')[1];

          //handle the "Retire" button if present
          if (find.text('Retire').evaluate().isNotEmpty) {
            final retireButton = find.text('Retire');
            expect(retireButton, findsWidgets);
            await tester.tap(retireButton.first);
            await tester.pumpAndSettle();
            await Future.delayed(Duration(seconds: 3));
          }

          //apply for the internship
          final applyButton = find.text('Apply');
          expect(applyButton, findsWidgets);
          await tester.tap(applyButton);
          await tester.pumpAndSettle();

          //verify successful application
          await Future.delayed(Duration(seconds: 4));
          expect(find.textContaining('Interview phase starts in'), findsOneWidget);

          //navigate back to the home page
          final editIcon = find.byIcon(Icons.arrow_back);
          await tester.tap(editIcon);
          await tester.pumpAndSettle();

          //open the menu
          var menuIcon = find.byIcon(Icons.menu);
          await tester.tap(menuIcon);
          await tester.pumpAndSettle();

          //open notifications
          var notificationIcon = find.byIcon(Icons.notifications);
          await tester.tap(notificationIcon);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          //verify that "Application Submitted" notification is present
          final notificationButtonSubmitted =
              find.text('Application Submitted').first;
          expect(notificationButtonSubmitted, findsOneWidget);

          //select the notification
          await tester.tap(notificationButtonSubmitted);
          await tester.pumpAndSettle();

          //close the notification
          final close = find.text('Close');
          expect(close, findsOneWidget);
          await tester.tap(close);
          await tester.pumpAndSettle();

          //clear all notifications
          final bin = find.byKey(Key("delete all"));
          expect(bin, findsOneWidget);
          await tester.tap(bin);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 4));

          //verify that there are no "Application Submitted" notifications remaining
          expect(find.text('New Application Received'), findsNothing);

          var drawerButton = find.byTooltip('Open navigation menu');
          await tester.tap(drawerButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //log out and log in as the company
          final logout = find.byIcon(Icons.logout);
          await tester.tap(logout);
          await tester.pumpAndSettle();

          //enter company credentials
          await tester.enterText(emailField, companyName + '@mail.it');
          await Future.delayed(Duration(seconds: 2));
          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));
          await tester.ensureVisible(loginButton);
          await tester.tap(loginButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify that the company home page is displayed
          await tester.pumpAndSettle();
          expect(find.byType(CompanyHomePage), findsOneWidget);

          drawerButton = find.byTooltip('Open navigation menu');
          await tester.tap(drawerButton);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));

          //verify that the "New Application Received" notification is present
          await tester.tap(notificationIcon);
          await tester.pumpAndSettle();
          await Future.delayed(Duration(seconds: 2));
          final notificationApplication =
              find.text('New Application Received').first;
          expect(notificationApplication, findsOneWidget);
        });
  });
}
