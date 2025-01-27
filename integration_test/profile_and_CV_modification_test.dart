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

      //navigate to "Student Info" page
      final ModifyInfo = find.text('Student Info');
      expect(ModifyInfo, findsOneWidget);
      await tester.tap(ModifyInfo);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

      //change student details
      final Name = find.byType(TextFormField).at(0);
      await tester.enterText(Name, 'Giulietta');
      await Future.delayed(Duration(seconds: 2));

      final Surame = find.byType(TextFormField).at(1);
      await tester.enterText(Surame, 'Saulla');

      final EnrolmentYear = find.byType(TextFormField).at(2);
      await tester.enterText(EnrolmentYear, '1492');

      final LinkToWebPage = find.byType(TextFormField).at(3);
      await tester.enterText(LinkToWebPage, 'https://github.com/GiulioSaulle');

      //scroll down and update other fields
      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      final PhoneNumber = find.byType(TextFormField).at(2);
      await tester.enterText(PhoneNumber, '+39 3278619056');

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 4));

      final Bio = find.byType(TextFormField).at(2);
      await tester.enterText(Bio, "Since I was young I studied computer science and I love to sing");

      await tester.drag(find.byType(MaterialApp), const Offset(0.0, -200),);
      await Future.delayed(Duration(seconds: 2));

      //update information
      final UpdateInformation = find.text('Update Information');
      expect(UpdateInformation, findsWidgets);
      await tester.tap(UpdateInformation.first);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));

      //open navigation menu and navigate to "Modify CV"
      menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final ModifyCV = find.text('Modify CV').at(1);
      expect(ModifyCV, findsOneWidget);
      await tester.tap(ModifyCV);
      await tester.pump();
      await Future.delayed(Duration(seconds: 2));

      //verify navigation to StudentCVPage
      expect(find.byType(StudentCVPage), findsOneWidget);

      //add experience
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

      //add skill
      final skill = find.byType(TextFormField).at(1);
      await tester.enterText(skill, 'Router skills (packet tracer)');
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
      final attitude = find.byType(TextFormField).at(1);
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

      //save CV
      final SaveCV = find.text('Save CV');
      expect(SaveCV, findsWidgets);
      await tester.tap(SaveCV.first);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 1));
    });
  });
}
