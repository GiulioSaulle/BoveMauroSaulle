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

  //group of tests for inviting a student to an internship
  group('internship CV collection company interaction', () {
    //setup executed once to initialize Firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    //test: verify navigation through internship creation and invitation process
    testWidgets('Navigates through internship creation', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //log in as a company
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

      //open the menu and notifications
      final menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //navigate to "Matches" section
      final Matches = find.text('Matches').first;
      expect(Matches, findsOneWidget);
      await tester.tap(Matches);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //locate the internship tile for a matched internship
      final internshipTileKey = Key('matchedInternship');
      final matchedInternshipTile = find.byKey(internshipTileKey).first;
      expect(matchedInternshipTile, findsOneWidget);

      //extract the title of the internship
      final titleWidget = tester.widget<Text>(
          find.descendant(
            of: matchedInternshipTile,
            matching: find.byType(Text).first,
          )
      );
      final extractedInternshipTitle = titleWidget.data!.split(': ').last;

      //tap on the matched internship tile
      await tester.tap(matchedInternshipTile);
      await tester.pumpAndSettle();

      //select a student from the list
      final studentIcon = find.byIcon(Icons.person).first;
      await tester.tap(studentIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //extract the email of the selected student
      final email = find.byKey(const Key("student_email_text"));
      expect(email, findsOneWidget);
      final emailWidget = tester.widget<Text>(email);
      final fullEmailText = emailWidget.data!;
      final actualEmail = fullEmailText.split(': ')[1].trim();

      //invite the student to the internship
      final inviteToInternship = find.text('Invite to Internship').first;
      expect(inviteToInternship, findsOneWidget);
      await tester.tap(inviteToInternship);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify the "CVcollection" stage is selected
      final CVcollection = find.text('CVcollection').first;
      expect(CVcollection, findsOneWidget);
      await tester.tap(CVcollection);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //navigate back to the previous page
      final editIcon = find.byIcon(Icons.arrow_back);
      await tester.tap(editIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //close the notification menu
      final close = find.text('Close').first;
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();

      //log out as the company
      final menuIcon2 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon2);
      await tester.pumpAndSettle();

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      //log in as the invited student
      final emailField2 = find.byType(TextField).at(0);
      final passwordField2 = find.byType(TextField).at(1);
      final loginButton2 = find.byType(ElevatedButton);

      await tester.enterText(emailField2, actualEmail);
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField2, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton2);
      await tester.tap(loginButton2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //open the student's notifications
      final menuIcon3 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon3);
      await tester.pumpAndSettle();

      final notificationIcon2 = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon2);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 7));

      //verify notification contains the internship title and department
      final internshipTitleFinder = find.byWidgetPredicate((widget) {
        return widget is Text &&
            widget.data!.contains(extractedInternshipTitle);
      });

      final departmentFinder = find.byWidgetPredicate((widget) {
        return widget is Text &&
            widget.data!.contains("Informatics");
      });

      expect(internshipTitleFinder, findsAny);
      expect(departmentFinder, findsAny);
    });
  });
}
