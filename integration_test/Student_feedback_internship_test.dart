import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/decorators/tiles.dart';

Future<void> deleteSubcollection(DocumentReference parentDoc, String subcollectionName) async {
  final subcollection = await parentDoc.collection(subcollectionName).get();
  for (var doc in subcollection.docs) {
    await doc.reference.delete();
  }
}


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

    testWidgets('Student gives feedback, verified by university', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter student credentials
      await tester.enterText(emailField, 'thomasbove@mail.it');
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


      // find right internship to give comment. In this case we tested the fact that also in
      // a internship that's completed we can submit feedback. (from RASD and DD we can submit
      // feedbacks on an internship that's completed before it gets archieved)
      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipCompletedFinder = find.text("InternshipCompleted");

        try {
          InternshipCompletedFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipCompleted",
            orElse: () => throw Exception(),
          );
          found = true; // Fixed variable name from 'found' to 'found2'
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      final elementWithInternshipCompleted = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipCompleted'),
      );

      expect(elementWithInternshipCompleted, findsAny);
      await tester.tap(elementWithInternshipCompleted.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      //look for a button or element with the text
      //'Give Feedback' and simulate a tap on the button
      final GiveFeedbackButton = find.text('Give Feedback');
      expect(GiveFeedbackButton, findsWidgets);
      await tester.tap(GiveFeedbackButton.first);
      await tester.pumpAndSettle();

      //enter feedback in the comment field
      final comments = find.byKey(Key('commentStudent'));
      await tester.enterText(comments, 'Ok internship experience');
      await Future.delayed(Duration(seconds: 2));



      // Locate all RatingBars
      final ratingBars = find.byType(RatingBar);

      // Ensure that there are exactly 4 RatingBars
      expect(ratingBars, findsNWidgets(3));

      //iterate through each RatingBar and interact with them
      for (int i = 0; i < 3; i++) {
        //get RatingBar
        var ratingBarFinder = ratingBars.at(i);
        expect(ratingBarFinder, findsOneWidget);

        // Get the position and size of the RatingBar
        final ratingBarRect = tester.getRect(ratingBarFinder);

        //calculate the tap position for the desired rating
        final desiredRating = i + 3;
        const totalStars = 10;

        //calculate rating the tap
        final offsetX = (ratingBarRect.right / totalStars) * desiredRating;
        await tester.tapAt(Offset(offsetX, ratingBarRect.center.dy));
        await tester.pumpAndSettle();
      }

      final SubmitFeedbackButton = find.text('Submit Feedback');
      expect(SubmitFeedbackButton, findsWidgets);
      await tester.tap(SubmitFeedbackButton.first);
      await tester.pumpAndSettle();


      var arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));



      var menu = find.byIcon(Icons.menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      //logout as student
      final logoutButton = find.byIcon(Icons.logout);
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));



      // enter as the uni to see if the feedback appears on the notification section of
      // the university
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


      bool found2 = false;
      int maxScrollAttempts2 = 20;
      int scrollAttempts2 = 0;

      while (!found2 && scrollAttempts2 < maxScrollAttempts2) {
        final InternshipOngoingFinder = find.text("InternshipCompleted");

        try {
          InternshipOngoingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipCompleted",
            orElse: () => throw Exception(),
          );
          found2 = true;
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts2++;
        }
      }


      final elementWithInternshipOngoing2 = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipCompleted'),
      );

      expect(elementWithInternshipOngoing2, findsAny);
      await tester.tap(elementWithInternshipOngoing2.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));


      bool found3 = false;
      const maxScrollAttempts3 = 20;
      int scrollAttempts3 = 0;

      while (!found3 && scrollAttempts3 < maxScrollAttempts3) {
        final commentFinder = find.text("Ok internship experience");
        if (commentFinder.evaluate().isNotEmpty) {
          found3 = true;
        } else {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts3++;
        }
      }

      final elementWithComment = find.text('Ok internship experience');


      expect(elementWithComment, findsAny);

      //now go back
      arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      menu = find.byIcon(Icons.menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //logout as student
      final notification = find.byIcon(Icons.notifications);
      await tester.tap(notification);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // We verify if there is a notification which contains the word Student Feedback Received
      // and the title of the internship for which this student has given feedback
      final feedbackReceived = find.textContaining("Student Feedback Received");
      final company = find.textContaining("InternshipCompleted");
      expect(feedbackReceived, findsAny);
      expect(company, findsAny);

      //Clean up

      // Delete the subcollection first
      final docRef = FirebaseFirestore.instance
          .collection('feedback')
          .doc('iT65WuzkLldTJtNFFZax');

      await deleteSubcollection(docRef, 'student_feedback');
    });
  });
}
