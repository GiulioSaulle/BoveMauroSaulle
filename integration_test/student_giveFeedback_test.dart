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
      final GiveFeedbackButton = find.text('Give Feedback');
      expect(GiveFeedbackButton, findsWidgets);
      await tester.tap(GiveFeedbackButton.first);
      await tester.pumpAndSettle();

      //enter feedback in the comment field
      final comments = find.byKey(Key('commentStudent'));
      await tester.enterText(comments, 'Great internship experience');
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

      final SubmitFeedbackButton = find.text('Submit Feedback');
      expect(SubmitFeedbackButton, findsWidgets);
      await tester.tap(SubmitFeedbackButton.first);
      await tester.pumpAndSettle();


      final arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));



      final menu = find.byIcon(Icons.menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      //logout as student
      final logoutButton = find.byIcon(Icons.logout);
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final emailField2 = find.byType(TextField).at(0);
      final passwordField2 = find.byType(TextField).at(1);
      final loginButton2 = find.byType(ElevatedButton);

      await tester.enterText(emailField2, 'Polimi@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField2, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton2);
      await tester.tap(loginButton2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      /*
      final menu2 = find.byIcon(Icons.menu);
      await tester.tap(menu2);
      await tester.pumpAndSettle();

      //open notifications
      var notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle(); */

      // scroll to find an internship with "Ongoing" status
      // scroll to find an internship with "Prova" status
      // ... previous code ...

      bool found2 = false;
      int maxScrollAttempts2 = 20;
      int scrollAttempts2 = 0;

      while (!found2 && scrollAttempts2 < maxScrollAttempts2) {
        final provaFinder = find.text("prova");

        try {
          provaFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "prova",
            orElse: () => throw Exception(),
          );
          found2 = true; // Fixed variable name from 'found' to 'found2'
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts2++;
        }
      }


      final elementWithProva = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('prova'),
      );

      expect(elementWithProva, findsAny);
      await tester.tap(elementWithProva.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));


      bool found3 = false;
      const maxScrollAttempts3 = 20;
      int scrollAttempts3 = 0;

      while (!found3 && scrollAttempts3 < maxScrollAttempts3) {
        final commentFinder = find.text("Great internship experience");
        if (commentFinder.evaluate().isNotEmpty) {
          found3 = true;
        } else {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts3++;
        }
      }

      final elementWithComment = find.text('Great internship experience');


      expect(elementWithComment, findsAny);

// ... rest of your test code ...


    });
  });
}
