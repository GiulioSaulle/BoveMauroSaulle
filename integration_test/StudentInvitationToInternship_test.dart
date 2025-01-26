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
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship CV collection company interaction', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship creation', (tester) async {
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

      final menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));


      final Matches = find.text('Matches').first;
      expect(Matches, findsOneWidget);
      await tester.tap(Matches);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // First find the ListTile using the key pattern
      // Create the key
      final internshipTileKey = Key('matchedInternship');

      // Find ALL widgets with this key, then take the first one
      final matchedInternshipTile = find.byKey(internshipTileKey).first;

      // Verify and interact
      expect(matchedInternshipTile, findsOneWidget);

      // Extract the title text before tapping
      final titleWidget = tester.widget<Text>(
          find.descendant(
            of: matchedInternshipTile,
            matching: find.byType(Text).first,
          )
      );
      final extractedInternshipTitle = titleWidget.data!.split(': ').last;

      // Proceed with interaction
      await tester.tap(matchedInternshipTile);
      await tester.pumpAndSettle();


      final studentIcon = find.byIcon(Icons.person).first;
      await tester.tap(studentIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final email = find.byKey(const Key("student_email_text"));
      expect(email, findsOneWidget);

      // Extract the full text from the widget
      final emailWidget = tester.widget<Text>(email);
      final fullEmailText = emailWidget.data!;

      // Extract just the email portion
      final actualEmail = fullEmailText.split(': ')[1].trim();


      final inviteToInternship = find.text('Invite to Internship').first;
      expect(inviteToInternship, findsOneWidget);
      await tester.tap(inviteToInternship);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final CVcollection = find.text('CVcollection').first;
      expect(CVcollection, findsOneWidget);
      await tester.tap(CVcollection);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final editIcon = find.byIcon(Icons.arrow_back);
      await tester.tap(editIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final close = find.text('Close').first;
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();

      final menuIcon2 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon2);
      await tester.pumpAndSettle();

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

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

      final menuIcon3 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon3);
      await tester.pumpAndSettle();

      final notificationIcon2 = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon2);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 7));


      // We verify if there is a notification which contains the word informatics
      // and the title of the internship for which this student has been invited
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