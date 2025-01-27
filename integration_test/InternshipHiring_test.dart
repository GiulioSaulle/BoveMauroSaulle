import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/decorators/tiles.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';


// TODO: add also some other check in case a company send an invitation for hiring and a student rejects it.

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship creation', () {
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
                (element) => (element.widget as Text).data == "Interviewing",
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

      final elementWithInterviewing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('Interviewing'),
      );

      expect(elementWithInterviewing, findsAny);
      await tester.tap(elementWithInterviewing.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await Future.delayed(Duration(seconds: 2));

      //final statusPageFinder = find.byType(CompanyInternshipStatus);
      //expect(statusPageFinder, findsOneWidget);
      //retrieve the internshipId from the widget
      //final statusPageWidget = tester.widget<CompanyInternshipStatus>(statusPageFinder);
      //final internshipId = statusPageWidget.internship.id;

      final interview = find.text('Interview').first;
      expect(interview, findsOneWidget);
      await tester.tap(interview);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final AddEvaluation = find.byKey(const Key("note_interview_field"));

      // Verify the TextField is found
      expect(AddEvaluation, findsOneWidget);

      // Simulate entering text into the TextField
      await tester.enterText(AddEvaluation, "This is the evaluation note");

      // Allow the UI to rebuild after text entry
      await tester.pumpAndSettle();

      // Verify the entered text is displayed correctly
      expect(find.text("This is the evaluation note"), findsOneWidget);
      FocusManager.instance.primaryFocus?.unfocus();


      // Locate all RatingBars
      final ratingBars = find.byType(RatingBar);

      // Ensure that there are exactly 4 RatingBars
      expect(ratingBars, findsNWidgets(4));

      // Iterate through each RatingBar and interact with them
      for (int i = 0; i < 4; i++) {
        // Get the specific RatingBar
        final ratingBarFinder = ratingBars.at(i);

        // Verify the RatingBar exists
        expect(ratingBarFinder, findsOneWidget);

        // Get the position and size of the RatingBar
        final ratingBarRect = tester.getRect(ratingBarFinder);

        // Calculate the tap position for the desired rating
        final desiredRating = i + 2; // Ratings: 2 stars for the first, 3 for the second, etc.
        final totalStars = 5; // Adjust based on the total number of stars in your RatingBar

        // Calculate the horizontal offset for the specific rating
        final offsetX = ratingBarRect.left + (ratingBarRect.width / totalStars) * desiredRating;

        // Simulate tapping on the specific star rating for this RatingBar
        await tester.tapAt(Offset(offsetX, ratingBarRect.center.dy));
        await tester.pumpAndSettle();
      }

      final saveEvaluation = find.text('Save Evaluation');
      expect(saveEvaluation, findsOneWidget);
      await tester.tap(saveEvaluation);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final close = find.text('Close');
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));


      // Locate the first 'Review' button by key
      final firstReviewButtonByKey = find.byKey(const Key('reviewButton')).first;

// Ensure the button exists
      expect(firstReviewButtonByKey, findsOneWidget);

// Tap the first 'Review' button
      await tester.tap(firstReviewButtonByKey);
      await tester.pumpAndSettle(); // Wait for the UI to settle




      // SEARCH FOR EMAIL SO THAT I CAN REINTRODUCE AFTER THE ID IN THE APPLICANTS
      // Search for widgets containing "Email: actualEmail@mail.it"
      // Search for the widget containing "Email: actualEmail@mail.it"
      final emailWidget = find.textContaining('Email:');

      // Ensure the widget is found
      expect(emailWidget, findsOneWidget);

      // Extract the email and save it in a local variable
      final emailText = (emailWidget.evaluate().single.widget as Text).data!;
      final email = emailText.replaceFirst('Email: ', ''); // Remove the "Email: " prefix

      // Now you can use the email variable later in your test
      print('Extracted Email: $email');

      late Future<Student> student;
      student = Student.getStudentByField('email', email);

      var uid1;
      // Resolve the Future to access the UID
      student.then((fetchedStudent) {
        uid1 = fetchedStudent.uid; // Assuming Student class has a `uid` property.
      }).catchError((error) {
        print("Error fetching student: $error");
      });

      // Locate and tap the 'Reject' button
      final rejectButton = find.text('Reject');
      expect(rejectButton, findsOneWidget);
      await tester.tap(rejectButton);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      // Locate and tap the back arrow icon
      final backArrowIcon = find.byIcon(Icons.arrow_back);
      expect(backArrowIcon, findsOneWidget);
      await tester.tap(backArrowIcon);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
      await tester.pumpAndSettle();

      // Locate and tap the second 'Review' button
      final secondReviewButton = find.text('Review').at(1);
      expect(secondReviewButton, findsAny);
      await tester.tap(secondReviewButton);
      await tester.pumpAndSettle(); // Wait for the UI to settle


      // SEARCH FOR EMAIL SO THAT I CAN REINTRODUCE AFTER THE ID IN THE APPLICANTS
      // Search for the widget containing "Email: actualEmail@mail.it"
      final emailWidget2 = find.textContaining('Email:').at(1);

      // Ensure the widget is found
      expect(emailWidget2, findsAny);

      // Extract the email and save it in a local variable
      final emailText2 = (emailWidget2.evaluate().single.widget as Text).data!;
      final email2 = emailText2.replaceFirst('Email: ', ''); // Remove the "Email: " prefix

      // Now you can use the email variable later in your test
      print('Extracted Email: $email2');

      late Future<Student> student2;
      student2 = Student.getStudentByField('email', email2);

      var uid2;
      // Resolve the Future to access the UID
      student2.then((fetchedStudent2) {
        uid2 = fetchedStudent2.uid; // Assuming Student class has a `uid` property.
      }).catchError((error) {
        print("Error fetching student: $error");
      });

      // Locate and tap the 'Hire' button
      final hireButton = find.text('Hire');
      expect(hireButton, findsOneWidget);
      await tester.tap(hireButton);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      // Locate and tap the back arrow icon
      final backArrowIcon2 = find.byIcon(Icons.arrow_back);
      expect(backArrowIcon2, findsOneWidget);
      await tester.tap(backArrowIcon2);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      // Locate and tap the back arrow icon
      final backArrowIcon3 = find.byIcon(Icons.arrow_back);
      expect(backArrowIcon3, findsOneWidget);
      await tester.tap(backArrowIcon3);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await Future.delayed(Duration(seconds: 2));

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();


      final emailField2 = find.byType(TextField).at(0);
      final passwordField2 = find.byType(TextField).at(1);
      final loginButton2 = find.byType(ElevatedButton);

      await tester.enterText(emailField2, email2);
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField2, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton2);
      await tester.tap(loginButton2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(CompanyHomePage), findsOneWidget);

      final drawerButton2 = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton2);
      await Future.delayed(Duration(seconds: 2));

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();


      final internshipNotification = find.text('Internship Acceptation').first;
      expect(internshipNotification, findsOneWidget);
      await tester.tap(internshipNotification);
      await tester.pumpAndSettle();

      final internshipAcceptation = find.text('Accept').first;
      expect(internshipAcceptation, findsOneWidget);
      await tester.tap(internshipAcceptation);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 5));

      // check that the employee gets updated in the firestore also and reset the status in the
      // status that was before this test.

      FirebaseFirestore.instance
          .collection('internships')
          .doc("UgunhMVITiIw1lLz4QwQ")
          .get()
          .then((docSnapshot) {
        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['employee'] != "") {
            FirebaseFirestore.instance
                .collection('internships')
                .doc("UgunhMVITiIw1lLz4QwQ")
                .update({'employee': "", 'applications': [uid1, uid2]});
          } else {
            throw Exception('Integration Test Error: Employee field is already empty.');
          }
        } else {
          throw Exception('Integration Test Error: Document does not exist.');
        }
      });


    });
  });
}