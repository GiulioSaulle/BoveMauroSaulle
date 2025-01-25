import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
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

      final ongoing = find
          .text('Ongoing')
          .first; // Find the text 'Ongoing'
      expect(ongoing, findsOneWidget); // Ensure there's at least one
      await tester.tap(ongoing);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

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


      final SubmitButton = find.text('Submit Feedback'); // Adjust as needed
      expect(SubmitButton, findsWidgets);
      await tester.tap(SubmitButton);
      await tester.pumpAndSettle();

    });
  });
}
