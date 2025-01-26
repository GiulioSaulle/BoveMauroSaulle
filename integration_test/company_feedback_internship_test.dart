import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship CV collection company interaction', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });
//company login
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


      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);
      await Future.delayed(Duration(seconds: 2));

      //flag if ongoing found
      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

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
      //internshipTile containing CVcollection
      final elementWithOngoing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('Ongoing'),
      );

      expect(elementWithOngoing, findsAny);
      await tester.tap(elementWithOngoing.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));
//look for a button or element with the text
// 'Give Feedback' and simulate a tap on the button.
      final applyButton = find.text('Give Feedback');
      expect(applyButton, findsWidgets);
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();

      final comments = find.byKey(Key('commentCompany'));
      await tester.enterText(comments, 'The intern is mediocre');
      await Future.delayed(Duration(seconds: 2));

      // Tap on ratings close to 5 stars for all categories.
      final punctualityRating = find.byKey(Key('punctualityRating'));
      await tester.tap(punctualityRating);
      await Future.delayed(Duration(seconds: 2));
      final skillLevelRating = find.byKey(Key('skillRating'));
      await tester.tap(skillLevelRating);
      await Future.delayed(Duration(seconds: 2));
      final workEthicRating = find.byKey(Key('workEthicRating'));
      await tester.tap(workEthicRating);

      await tester.pumpAndSettle();


      final SubmitButton = find.text('Submit Feedback'); //adjust as needed
      expect(SubmitButton, findsWidgets);
      await tester.tap(SubmitButton);
      await tester.pumpAndSettle();

      final CompanyFeedbacks = find.text('Company Feedback'); //adjust as needed
      expect(CompanyFeedbacks, findsWidgets);
      await tester.tap(CompanyFeedbacks);
      await tester.pumpAndSettle();


      final textFinder = find.text('The intern is mediocre');
      expect(textFinder, findsOneWidget);

    });
  });
}
