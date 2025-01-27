import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/university_homepage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //test for giving feedback and verifying it across different profiles
  group('Feedback Process Test', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Student gives feedback, verified by company and university', (tester) async {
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

      //scroll to find an internship with "Ongoing" status
      bool found = false;
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.byKey(const Key("status_check"));

        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Ongoing",
            orElse: () => throw Exception(),
          );
          found = true;
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }

      //find the internship tile containing "Ongoing"
      final elementWithOngoing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('Ongoing'),
      );

      //ensure the internship tile with "Ongoing" is found
      expect(elementWithOngoing, findsAny);
      await tester.tap(elementWithOngoing.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //look for a button or element with the text
      //'Give Feedback' and simulate a tap on the button
      final applyButton = find.text('Give Feedback');
      expect(applyButton, findsWidgets);
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();

      //enter feedback in the comment field
      final comments = find.byKey(Key('commentStudent'));
      await tester.enterText(comments, 'The internship is great');
      await Future.delayed(Duration(seconds: 2));



      //tap on ratings close to 5 stars for all categories
      final flexibilityRating = find.byKey(Key('Flexibility'));
      await tester.tap(flexibilityRating);
      await Future.delayed(Duration(seconds: 2));
      final learningexperienceRating = find.byKey(Key('Learning Experience'));
      await tester.tap(learningexperienceRating);
      await Future.delayed(Duration(seconds: 2));
      final managementsupportRating = find.byKey(Key('Management Support'));
      await tester.tap(managementsupportRating);

      final commentField = find.byKey(Key('Comment'));
      await tester.enterText(commentField, 'Great internship experience');
      await Future.delayed(Duration(seconds: 2));





      //logout as student
      final logoutButton = find.byIcon(Icons.logout);
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      //company logs in
      await tester.enterText(emailField, 'company@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      //verify navigation to CompanyHomePage
      final CompanyFeedbacks = find.text('Company Feedback'); //adjust as needed
      expect(CompanyFeedbacks, findsWidgets);
      await tester.tap(CompanyFeedbacks);
      await tester.pumpAndSettle();

      //verify the feedback is displayed correctly
      final textFinder = find.text('Great internship experience');
      expect(textFinder, findsOneWidget);

      //logout as company
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      //university logs in
      await tester.enterText(emailField, 'university@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      final UniversityFeedbacks = find.text('University Feedback'); //adjust as needed
      expect(UniversityFeedbacks, findsWidgets);
      await tester.tap(UniversityFeedbacks);
      await tester.pumpAndSettle();

//verify the feedback is displayed correctly
      final textFiinder = find.text('Great internship experience');
      expect(textFiinder, findsOneWidget);

    });
  });
}
