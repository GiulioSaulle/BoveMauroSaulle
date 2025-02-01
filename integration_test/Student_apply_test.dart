import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';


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

          // try to find our testing internship called InternshipCVcollection
          bool found = false;
          int maxScrollAttempts = 20;
          int scrollAttempts = 0;

          while (!found && scrollAttempts < maxScrollAttempts) {
            final InternshipCVcollectionFinder = find.text("InternshipCVcollection");

            try {
              InternshipCVcollectionFinder.evaluate().firstWhere(
                    (element) => (element.widget as Text).data == "InternshipCVcollection",
                orElse: () => throw Exception(),
              );
              found = true; // Fixed variable name from 'found' to 'found2'
            } catch (_) {
              await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
              await tester.pumpAndSettle();
              scrollAttempts++;
            }
          }


          // if found we tap on it to enter
          final elementWithInternshipCVcollection = find.descendant(
            of: find.byType(InternshipTile),
            matching: find.text('InternshipCVcollection'),
          );



          expect(elementWithInternshipCVcollection, findsAny);
          await tester.tap(elementWithInternshipCVcollection.first);
          await tester.pumpAndSettle();
          await Future.delayed(const Duration(seconds: 2));

          //handle the "Retire" button if present
          //in this way if the student was already applied we test also this functionality
          if (find.text('Retire').evaluate().isNotEmpty) {
            final retireButton = find.text('Retire');
            expect(retireButton, findsWidgets);
            await tester.tap(retireButton.first);
            await tester.pumpAndSettle();
            await Future.delayed(Duration(seconds: 3));
          }
          await tester.pumpAndSettle();

          //apply for the internship
          final applyButton = find.text('Apply');
          expect(applyButton, findsWidgets);
          await tester.tap(applyButton);
          await tester.pumpAndSettle();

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
          await tester.enterText(emailField, "informatics@mail.it");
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
