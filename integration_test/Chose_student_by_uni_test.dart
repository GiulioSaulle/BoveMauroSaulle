import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';




void main() {
  //initialize the integration test
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for company interaction
  group('Chose Student and send invitation', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });


    testWidgets('A company chose a student watching by his/her uni and send invitation', (tester) async {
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

      // Navigates to university details
      final applyButton = find.text('Universities');
      expect(applyButton, findsWidgets);
      await tester.tap(applyButton.first);
      await tester.pumpAndSettle();

      bool found = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts = 20;
      int scrollAttempts = 0;

      //scroll through the uni to find one that's called Polimi
      while (!found && scrollAttempts < maxScrollAttempts) {
        final statusWidgets = find.text("Polimi");
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "Polimi",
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

      final PolimiUni = find.text('Polimi');

      //click on polimi
      expect(PolimiUni, findsAny);
      await tester.tap(PolimiUni.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 7));

      await Future.delayed(Duration(seconds: 2));

      bool found2 = false;

      //max scroll attempts, prevents infinite loop
      const maxScrollAttempts2 = 20;
      int scrollAttempts2 = 0;

      //scroll through the student to find one that's called simone mauro
      while (!found2 && scrollAttempts2 < maxScrollAttempts2) {
        final statusWidgets = find.text("simone mauro");
        try {
          statusWidgets.evaluate().firstWhere(
                (element) => (element.widget as Text).data == "simone mauro",
            orElse: () => throw Exception(),
          );
          found2 = true;
        } catch (_) {
          //continue scrolling
          await tester.drag(find.byType(Scrollable).at(0), const Offset(0, -400));
          await tester.pumpAndSettle();
          scrollAttempts2++;
        }
      }

      final simoMauroElement = find.text('simone mauro');

      expect(simoMauroElement, findsAny);
      await tester.tap(simoMauroElement.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 3));

      //SIMULATING COMPANY TAKING A LOOK AT THE SKILLS ATTITUDES AND EXPERIENCE
      //OF THIS "SIMONE MAURO"
      final skillButton = find.text('Skills');
      expect(skillButton, findsWidgets);
      await tester.tap(skillButton.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final attitudesButton = find.text('Attitudes');
      expect(attitudesButton, findsWidgets);
      await tester.tap(attitudesButton.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //Find lay as attitudes :-)
      final lazy = find.text('- lazy');
      expect(lazy, findsWidgets);

      final inviteToInternship = find.text('Invite to Internship');
      expect(inviteToInternship, findsWidgets);
      await tester.tap(inviteToInternship.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //Inviting simo mauro to the internship named InternshipCVcollection
      final InternshipCVcollection = find.text('InternshipCVcollection');
      expect(InternshipCVcollection, findsWidgets);
      await tester.tap(InternshipCVcollection.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //COMING BACK TO LOGOUT AND SEE IF TO SIMONE MAURO THE NOTIFICATION WAS SENT
      final arrowback = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback);
      await tester.pumpAndSettle();

      final arrowback2 = find.byIcon(Icons.arrow_back);
      await tester.tap(arrowback2);
      await tester.pumpAndSettle();



      //log out as the company
      final menuIcon2 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon2);
      await tester.pumpAndSettle();

      final logout = find.byIcon(Icons.logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      //log in as the invited student
      final emailField2 = find.byType(TextField).at(0);
      final passwordField2 = find.byType(TextField).at(1);
      final loginButton2 = find.byType(ElevatedButton);

      // login this time as the student simone mauro
      await tester.enterText(emailField2, "smauro2002@gmail.com");
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField2, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton2);
      await tester.tap(loginButton2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //open the student's notifications
      final menuIcon3 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon3);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 7));

      // We verify if there is a notification which contains the word informatics
      // and the title of the internship for which this student has been invited
      final internshipTitleFinderCheck = find.byWidgetPredicate((widget) {
        if (widget is Text) {
          // Trim both strings to avoid issues with extra spaces or newlines
          final textData = widget.data?.trim();
          final title = "InternshipCVcollection"!.trim();
          return textData != null && textData.contains(title);
        }
        return false;
      });

      final departmentFinder = find.byWidgetPredicate((widget) {
        return widget is Text &&
            widget.data!.contains("Informatics");
      });

      expect(departmentFinder, findsAny);
      expect(internshipTitleFinderCheck, findsAny);


    });
  });
}