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

  //group of tests for company interaction with internship CV collection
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


      //search for an internship with "Ongoing" status
      bool found = false;

      //limit the number of scroll attempts
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.byKey(const Key("status_check"));

        //check if "Ongoing" is present
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Ongoing",
            orElse: () => throw Exception(),
          );
          found = true;
        } catch (_) {
          //continue scrolling
          await tester.drag(
              find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts++;
        }
      }

      //verify that "Ongoing" is found
      expect(found, isTrue, reason: 'Ongoing not found after scrolling');

      //find the internship tile containing "Ongoing"
      final elementWithOngoing = find.descendant(
        of: find.byType(InternshipTile),
        matching: find.text('Ongoing'),
      );

      //select the internship
      expect(elementWithOngoing, findsAny);
      await tester.tap(elementWithOngoing.first);
      await tester.pumpAndSettle();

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

      FirebaseFirestore.instance
          .collection('internships')
          .doc("UgunhMVITiIw1lLz4QwQ")
          .get()
          .then((docSnapshot) {
        if (docSnapshot.exists) {
          final data = docSnapshot.data();
          if (data?['status'] != "ongoing") {
            FirebaseFirestore.instance
                .collection('internships')
                .doc("UgunhMVITiIw1lLz4QwQ")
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
