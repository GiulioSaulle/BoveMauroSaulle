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


// Test that the CV can be seen from the app.
// PRECONDITION: user Giulio Saulle exists
// FURTHER PRECOND: user Giulietta Saulla has also a CV in the respective section.
// while this other precondition is not necessarily needed for the test to pass
// it could be better to see a case where the CV is present rather than having a case where
// we see the script "No CV available for this student"
// EXPECTED OUTPUT: the CV (if present) appears on the screen of the phone.

void main() {
  //initialize the integration test
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests
  group('See CV', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });


    testWidgets('See CV if present', (tester) async {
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

      final applyButton = find.text('Students');
      expect(applyButton, findsWidgets);
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();


      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      //scroll through the internships to find one with "Ongoing" status
      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.text("Giulio Saulle");

        //check if found "Ongoing"
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Giulio Saulle",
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

      final giulioStudent = find.text('Giulio Saulle');

      //ensure the internship tile with "Ongoing" is found
      expect(giulioStudent, findsAny);
      await tester.tap(giulioStudent.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // assure View Cv is there and no unexpected errors occurs when touching View CV button
      final viewCV = find.text('View CV');
      expect(viewCV, findsOneWidget);
      await tester.tap(viewCV);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 5));

    });
  });
}