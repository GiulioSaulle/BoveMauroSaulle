import 'package:cloud_firestore/cloud_firestore.dart';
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

  //group of tests
  group('Terminating internship', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });


    testWidgets('Terminating internship from company profile', (tester) async {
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

      // find the right test internship.
      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipOngoingFinder = find.text("InternshipOngoing");

        try {
          InternshipOngoingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipOngoing",
            orElse: () => throw Exception(),
          );
          found = true; // Fixed variable name from 'found' to 'found2'
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      final elementWithInternshipOngoing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipOngoing'),
      );

      expect(elementWithInternshipOngoing, findsAny);
      await tester.tap(elementWithInternshipOngoing.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      final delete = find.byIcon(Icons.delete);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // insecurity from company's part and a way for us to test cancel button
      final cancel = find.text('Cancel');
      await tester.tap(cancel);
      expect(cancel, findsOneWidget);
      await Future.delayed(Duration(seconds: 2));

      final deleteFinal = find.byIcon(Icons.delete);
      await tester.tap(deleteFinal);
      await Future.delayed(Duration(seconds: 2));

      // now company terminates internship
      final terminate = find.text('Terminate');
      expect(terminate, findsOneWidget);
      await tester.tap(terminate);
      await Future.delayed(Duration(seconds: 4));

      //CLEAN UP FIREBASE
      FirebaseFirestore.instance
          .collection('internships')
          .doc("psNGneYcFYhGvLgBNdW8")
          .get()
          .then((docSnapshot) {
        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['status'] != "Ongoing") {
            FirebaseFirestore.instance
                .collection('internships')
                .doc("psNGneYcFYhGvLgBNdW8")
                .update({'status': "Ongoing"});
          } else {
            throw Exception('Integration Test Error: Firebase was not correctly set');
          }
        } else {
          throw Exception('Integration Test Error: Document does not exist.');
        }
      });
    });

    // basically the same test but from student's perspective
    testWidgets('Terminating internship from student profile', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter login credentials
      await tester.enterText(emailField, 'giuliosaulle@polimi.it');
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
      expect(find.byType(StudentHomePage), findsOneWidget);
      await Future.delayed(Duration(seconds: 2));


      bool found = false;
      int maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final InternshipOngoingFinder = find.text("InternshipOngoing");

        try {
          InternshipOngoingFinder.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "InternshipOngoing",
            orElse: () => throw Exception(),
          );
          found = true; // Fixed variable name from 'found' to 'found2'
        } catch (_) {
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }


      final elementWithInternshipOngoing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('InternshipOngoing'),
      );

      expect(elementWithInternshipOngoing, findsAny);
      await tester.tap(elementWithInternshipOngoing.first);
      await tester.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 2));

      final deleteFinal = find.byIcon(Icons.delete);
      await tester.tap(deleteFinal);
      await Future.delayed(Duration(seconds: 2));

      // now company terminates internship
      final terminate = find.text('Terminate');
      expect(terminate, findsOneWidget);
      await tester.tap(terminate);
      await Future.delayed(Duration(seconds: 4));

      //CLEAN UP FIREBASE
      FirebaseFirestore.instance
          .collection('internships')
          .doc("psNGneYcFYhGvLgBNdW8")
          .get()
          .then((docSnapshot) {
        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['status'] != "Ongoing") {
            FirebaseFirestore.instance
                .collection('internships')
                .doc("psNGneYcFYhGvLgBNdW8")
                .update({'status': "Ongoing"});
          } else {
            throw Exception('Integration Test Error: Firebase was not correctly set');
          }
        } else {
          throw Exception('Integration Test Error: Document does not exist.');
        }
      });
    });
  });
}
