import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/student_homepage.dart';



import 'package:swe2/main.dart' as app;
// If you need direct access to MyApp, you could do:
// import 'package:swe2/main.dart';

void main() {
  // Binding for integration tests
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Student Modify his/her info and his/her CV', () {
    // Initialize Firebase once before all tests
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Student applies to an internship successfully', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      // 1. Log in
      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'giuliosaulle@polimi.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      // 2. Ensure the home page is visible
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      expect(find.byType(StudentHomePage), findsOneWidget);
      await Future.delayed(Duration(seconds: 2));

      final menuIcon3 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon3);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 4));


      final ModifyInfo = find.text('Student Info');
      expect(ModifyInfo, findsOneWidget); // Ensure there's at least one
      await tester.tap(ModifyInfo);
      await tester.pump();
      await Future.delayed(Duration(seconds: 7));


      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 7));


      // CHANGE NAME
      final Name = find.byType(TextFormField).at(1);
      await tester.enterText(Name, 'Giulietta');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 3));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 4));


      // CHANGE SURNAME
      final Surame = find.byType(TextFormField).at(2);
      await tester.enterText(Surame, 'Saulla');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 4));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 4));

      // CHANGE ENROLMENT YEAR
      final EnrolmentYear = find.byType(TextFormField).at(3);
      await tester.enterText(EnrolmentYear, '1492');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 4));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 4));

      // CHANGE LINK TO WEBPAGE
      final LinkToWebPage = find.byType(TextFormField).at(4);
      await tester.enterText(LinkToWebPage, 'https://github.com/GiulioSaulle');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 4));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 4));

      // CHANGE PHONE NUMBER
      final PhoneNumber = find.byType(TextFormField).at(5);
      await tester.enterText(PhoneNumber, '+39 3278619056');
      FocusManager.instance.primaryFocus?.unfocus();
      await Future.delayed(Duration(seconds: 4));

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, 200),);
      await Future.delayed(Duration(seconds: 4));


      // CHANGE BIOGRAPHY
      final Bio = find.byType(TextFormField).at(6);
      await tester.enterText(Bio, "Since I was young I studied computer science and I love to sing");
      await Future.delayed(Duration(seconds: 2));
      FocusManager.instance.primaryFocus?.unfocus();

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 4));


      // UPDATE INFORMATION
      final UpdateInformation = find.text('Update Information');
      expect(UpdateInformation, findsWidgets);
      await tester.tap(UpdateInformation.first); // Changed from AddSkill to SaveCV
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      final menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final ModifyCV = find.text('Modify CV');
      expect(ModifyCV, findsOneWidget); // Ensure there's at least one
      await tester.tap(ModifyCV);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

      await Future.delayed(Duration(seconds: 2));

      // ADD EXPERIENCE
      final experience = find.byType(TextFormField).at(0);
      await tester.enterText(experience, 'Experienced in managing network');
      await Future.delayed(Duration(seconds: 2));
      final AddExperience = find.text('Add Experience');
      expect(AddExperience, findsWidgets);
      await tester.tap(AddExperience.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      FocusManager.instance.primaryFocus?.unfocus();

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      // SKILL
      final skill = find.byType(TextFormField).at(1);
      await tester.enterText(skill, 'Router skills (packet tracer)');
      await Future.delayed(Duration(seconds: 2));
      final AddSkill = find.text('Add Skill');
      expect(AddSkill, findsWidgets);
      await tester.tap(AddSkill.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
      FocusManager.instance.primaryFocus?.unfocus();

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      // ATTITUDE
      final attitude = find.byType(TextFormField).at(2); // Changed to `.at(2)` for correct indexing
      await tester.enterText(attitude, 'I tend to do nothing');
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

      // SAVE CV
      final SaveCV = find.text('Save CV');
      expect(SaveCV, findsWidgets);
      await tester.tap(SaveCV.first); // Changed from AddSkill to SaveCV
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));

      /*
      final menuIcon2 = find.byIcon(Icons.menu);
      await tester.tap(menuIcon2);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();
      */
    });
  });
}
