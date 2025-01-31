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
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_application_company.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';


// TODO: add also some other check in case a company send an invitation for hiring and a student rejects it.

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship review and hiring', () {
    late String uid1;
    late String uid2;
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await FirebaseFirestore.instance.collection('test_var').get();

      // take the values of the 2 students that needs to be reinserted for testing.
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data();
        if (data.containsKey('uid1')) {
          print("UID1: ${data['uid1']}");
          uid1 = data['uid1'];

        }
        if (data.containsKey('uid2')) {
          print("UID2: ${data['uid2']}");
          uid2 = data['uid2'];
        }
      }
    });


    testWidgets('Company review some student, reject one and hire another one', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      //login as ussual test company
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

      // find right internship in interviewing that we use for testing purpose.
      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipInterviewingFinder = find.text("InternshipInterviewing");
        try {
          InternshipInterviewingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipInterviewing",
            orElse: () => throw Exception(),
          );
          found = true;
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      // localize the item and click
      final elementWithInternshipInterviewing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipInterviewing'),
      );

      //assure db is updated for user finding
      FirebaseFirestore.instance
          .collection('internships')
          .doc("UgunhMVITiIw1lLz4QwQ")
          .update({'employee': "", 'applications': [uid1, uid2]});

      expect(elementWithInternshipInterviewing, findsAny);
      await tester.tap(elementWithInternshipInterviewing.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // scroll down
      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -300));
      await Future.delayed(Duration(seconds: 2));

      // find first student and give a feedback for his interview happened outside the system
      var interview = find.text('Interview').first;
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

      //iterate through each RatingBar and interact with them
      for (int i = 0; i < 4; i++) {
        //get RatingBar
        var ratingBarFinder = ratingBars.at(i);
        expect(ratingBarFinder, findsOneWidget);

        //Get the position and size of the RatingBar
        final ratingBarRect = tester.getRect(ratingBarFinder);

        //calculate the tap position for the desired rating
        final desiredRating = i + 2;
        const totalStars = 10;

        //calculate rating the tap
        final offsetX = (ratingBarRect.right / totalStars) * desiredRating;
        await tester.tapAt(Offset(offsetX, ratingBarRect.center.dy));
        await tester.pumpAndSettle();
      }

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -300));
      await Future.delayed(Duration(seconds: 2));

      final saveEvaluation = find.text('Save Evaluation');
      expect(saveEvaluation, findsOneWidget);
      await tester.tap(saveEvaluation);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));
      await tester.pumpAndSettle();

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final close = find.text('Close');
      expect(close, findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -300));
      await Future.delayed(Duration(seconds: 2));

      //locate the first 'Review' button by key
      final firstReviewButtonByKey = find.byKey(const Key('reviewButton')).first;

      //ensure the button exists
      expect(firstReviewButtonByKey, findsOneWidget);

      //tap the first 'Review' button
      await tester.tap(firstReviewButtonByKey);
      await tester.pumpAndSettle(); // Wait for the UI to settle


      // SEARCH FOR EMAIL SO THAT I CAN REINTRODUCE AFTER THE ID IN THE APPLICANTS
      // Search for widgets containing "Email: actualEmail@mail.it"
      // Search for the widget containing "Email: actualEmail@mail.it"
      final emailWidget = find.textContaining('Email:');

      // Ensure the widget is found
      expect(emailWidget, findsOneWidget);

      //extract the email and save it in a local variable
      final emailText = (emailWidget.evaluate().single.widget as Text).data!;
      //remove the "Email: " prefix
      final email = emailText.replaceFirst('Email: ', '');

      // Now we can use the email variable later in your test
      print('Extracted Email: $email');

      late Future<Student> student;
      student = Student.getStudentByField('email', email);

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
      await tester.pumpAndSettle();


      // return back and simulate a little bit of time and then return back and hire a candidate
      bool found2 = false;
      int maxScrollAttempts2 = 20;
      int scrollAttempts2 = 0;

      while (!found2 && scrollAttempts2 < maxScrollAttempts2) {
        final InternshipInterviewingFinder = find.text("InternshipInterviewing");

        try {
          InternshipInterviewingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipInterviewing",
            orElse: () => throw Exception(),
          );
          found2 = true;
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts2++;
        }
      }


      final elementWithInternshipInterviewing2 = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipInterviewing'),
      );

      //update db for user finding
      FirebaseFirestore.instance
          .collection('internships')
          .doc("UgunhMVITiIw1lLz4QwQ")
          .update({'applications': [uid1, uid2]});

      expect(elementWithInternshipInterviewing2, findsAny);
      await tester.tap(elementWithInternshipInterviewing2.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -200));
      await tester.pumpAndSettle();

      //locate and tap the second 'Review' button
      final secondReviewButton = find.text('Review').at(0);
      expect(secondReviewButton, findsAny);
      await tester.tap(secondReviewButton);
      await tester.pumpAndSettle(); // Wait for the UI to settle

      Student student1 = await Student.getStudentByField('uid', uid1);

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

      final drawerButton = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final emailField2 = find.byType(TextField).at(0);
      final passwordField2 = find.byType(TextField).at(1);
      final loginButton2 = find.byType(ElevatedButton);
      print(student1.email);

      await tester.enterText(emailField2, student1.email);
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField2, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton2);
      await tester.tap(loginButton2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 5));
      expect(find.byType(StudentHomePage), findsOneWidget);

      final drawerButton2 = find.byTooltip('Open navigation menu');
      await tester.tap(drawerButton2);
      await tester.pumpAndSettle();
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
                .update({'status': 'Interviewing','employee': "", 'applications': [uid1, uid2]});
          } else {
            throw Exception('Integration Test Error: Employee field is already empty.');
          }
        } else {
          throw Exception('Integration Test Error: Document does not exist.');
        }
      });

      await Future.delayed(Duration(seconds: 5));

      //make sure also to update the status after emptying the employee field.
      FirebaseFirestore.instance
          .collection('internships')
          .doc("UgunhMVITiIw1lLz4QwQ")
          .get()
          .then((docSnapshot) {
        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['status'] != "Interviewing") {
            FirebaseFirestore.instance
                .collection('internships')
                .doc("UgunhMVITiIw1lLz4QwQ")
                .update({'status': 'Interviewing'});
          } else {
            throw Exception('Integration Test Error: status field is already interviewing.');
          }
        } else {
          throw Exception('Integration Test Error: Document does not exist.');
        }
      });


    });
  });
}