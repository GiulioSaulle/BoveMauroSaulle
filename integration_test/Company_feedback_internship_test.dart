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
  //initialize the integration test
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for company interaction with internship CV collection
  group('internship CV collection company interaction', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });


    testWidgets('Navigates through internship creation', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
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
      await Future.delayed(Duration(seconds: 2));


      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      //scroll through the internships to find one with "Ongoing" status
      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.byKey(const Key("status_check"));

        //check if found "Ongoing"
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Ongoing",
            orElse: () => throw Exception(),
          );
          found = true;
        } catch (_) {
          //continue scrolling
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
      final comments = find.byKey(Key('commentCompany'));
      await tester.enterText(comments, 'The intern is mediocre');
      await Future.delayed(Duration(seconds: 2));

      //tap on ratings close to 5 stars for all categories
      final punctualityRating = find.byKey(Key('punctualityRating'));
      await tester.tap(punctualityRating);
      await Future.delayed(Duration(seconds: 2));
      final skillLevelRating = find.byKey(Key('skillRating'));
      await tester.tap(skillLevelRating);
      await Future.delayed(Duration(seconds: 2));
      final workEthicRating = find.byKey(Key('workEthicRating'));
      await tester.tap(workEthicRating);

      await tester.pumpAndSettle();

      //tap the submit feedback button
      final SubmitButton = find.text('Submit Feedback');
      expect(SubmitButton, findsWidgets);
      await tester.tap(SubmitButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //navigate to the company feedback page
      final CompanyFeedbacks = find.text('Company Feedback');
      expect(CompanyFeedbacks, findsWidgets);
      await tester.tap(CompanyFeedbacks);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -300));
      await Future.delayed(Duration(seconds: 2));


      //verify the feedback is displayed correctly
      final textFinder = find.text('The intern is mediocre').first;
      expect(textFinder, findsAny);
    });
  });
}
