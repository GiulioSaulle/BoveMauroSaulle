import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/student_cv.dart';

void main() {
  //initialize the integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  //group of tests for modifying student information and CV
  group('Student Modify his/her info and his/her CV', () {
    //setup executed once to initialize firebase
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    //test: verifies the process of modifying student information and CV
    testWidgets('Student applies to an internship successfully', (tester) async {
      //load the main app
      await tester.pumpWidget(MyApp(user: null,));

      //find email and password text fields and the login button
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      //enter student login credentials
      await tester.enterText(emailField, 'giuliosaulle@polimi.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      //verify navigation to StudentHomePage
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      expect(find.byType(StudentHomePage), findsOneWidget);
      await Future.delayed(Duration(seconds: 2));

      //open navigation menu
      var menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final ModifyCV = find.text('Modify CV');
      expect(ModifyCV, findsOneWidget);
      await tester.tap(ModifyCV);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

      //verify navigation to StudentCVPage
      expect(find.byType(StudentCVPage), findsOneWidget);

      //add experience
      final experience = find.byKey(const Key('experienceField'));;
      await tester.enterText(experience, 'Experience in C');
      await Future.delayed(Duration(seconds: 2));
      final AddExperience = find.text('Add Experience');
      expect(AddExperience, findsWidgets);
      await tester.tap(AddExperience.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      FocusManager.instance.primaryFocus?.unfocus();

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      //add skill
      final skill = find.byKey(const Key('skillField'));;
      await tester.enterText(skill, 'Packet tracer');
      await Future.delayed(Duration(seconds: 2));
      final AddSkill = find.text('Add Skill');
      expect(AddSkill, findsWidgets);
      await tester.tap(AddSkill.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      FocusManager.instance.primaryFocus?.unfocus();

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -300),);
      await Future.delayed(Duration(seconds: 2));

      //add attitude
      final attitude = find.byKey(const Key('attitudeField'));;
      await tester.enterText(attitude, 'lazy');
      await Future.delayed(Duration(seconds: 2));
      final AddAttitude = find.text('Add Attitude');
      expect(AddAttitude, findsWidgets);
      await tester.tap(AddAttitude.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 2));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      //save CV
      final SaveCV = find.text('Save CV');
      expect(SaveCV, findsWidgets);
      await tester.tap(SaveCV.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      //  Exit Modify CV using hamburger menu
      // Reopen navigation drawer
      final menuIcon2 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon2);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      // Tap Modify CV again to exit
      final homeButton = find.text('Home');
      await tester.tap(homeButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final menuIcon3 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon3);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      // Tap Modify CV again to exit
      final modifyCVButton = find.text('Modify CV');
      await tester.tap(modifyCVButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // 2. Scroll and verify added text with retry mechanism
      final textsToFind = [
        '- Experience in C',
        '- Packet tracer',
        '- lazy',
      ];

      for (final text in textsToFind) {
        bool textFound = false;
        const maxScrollAttempts = 20;
        const scrollOffset = -100.0;

        for (int attempt = 0; attempt < maxScrollAttempts; attempt++) {
          await tester.pumpAndSettle();

          // Check if text is visible
          if (find.text(text).evaluate().isNotEmpty) {
            textFound = true;
            break;
          }

          // Scroll down if not found
          await tester.drag(find.byType(MaterialApp), const Offset(0.0, scrollOffset));
          await tester.pumpAndSettle();
          await Future.delayed(Duration(milliseconds: 500));
        }

        expect(textFound, true, reason: 'Text "$text" not found after scrolling');
      }

      // Cleanup  data
      // Add this at the END of your test
      try {
        final studentDocRef = FirebaseFirestore.instance
            .collection('student')
            .doc("h09YBTWyBTZd6gt95LNv6gMTGbA2");


        await studentDocRef.update({
           'cv.skills': [],
           'cv.attitudes': [],
           'cv.experience': [],
        });

        print('Successfully cleaned up CV data in Firebase');
      } catch (e) {
        print('Error during CV cleanup: $e');
        rethrow;
      }
    });
  });
}
