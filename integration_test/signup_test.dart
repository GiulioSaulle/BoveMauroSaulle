import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:location_picker_text_field/open_street_location_picker.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:integration_test/integration_test.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/home/university_homepage.dart';
import 'package:swe2/screens/registration/signup_company.dart';
import 'package:swe2/screens/registration/signup_student.dart';
import 'package:swe2/screens/registration/signup_university.dart';
import 'package:swe2/services/firestore_service.dart';
import 'package:swe2/services/utility_functions.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('sign up', (){
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });
    testWidgets('signup as a new student', (tester) async {
          await tester.pumpWidget(MyApp(user: null,));

          final typeSelectionButton = find.byType(TextButton);
          await tester.tap(typeSelectionButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          final studentButton = find.byType(ElevatedButton).at(0);
          await tester.tap(studentButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          expect(find.byType(SignUpStudent), findsOneWidget);

          //scroll down
          //await tester.drag(find.byType(Column), const Offset(0.0, -600));

          final singupButton = find.byType(ElevatedButton);
          await tester.ensureVisible(singupButton);

          //ATTENTION!
          //location picker has a textfield inside his widget
          //so it counts as 0 instance
          final locationField = find.byType(LocationPicker);
          final nameField = find.byType(TextField).at(1);
          final surnameField = find.byType(TextField).at(2);
          final universityField = find.byType(TextField).at(3);
          final emailField = find.byType(TextField).at(4);
          final passwordField = find.byType(TextField).at(5);

          await tester.enterText(locationField, 'Piazzale Milano');
          await tester.pumpAndSettle();
          final firstOptionLocation = find.textContaining('Piazzale Milano').at(1);
          await Future.delayed(Duration(seconds: 1));
          await tester.tap(firstOptionLocation);
          await tester.pumpAndSettle();

          await tester.enterText(nameField, 'test');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(surnameField, 'testone');
          await Future.delayed(Duration(seconds: 2));

          await tester.tap(universityField);
          await tester.enterText(universityField, 'P');
          await Future.delayed(Duration(seconds: 6));
          final firstOptionUniversity = find.textContaining('Polimi').first;
          await Future.delayed(Duration(seconds: 6));
          await tester.tap(firstOptionUniversity);

          //expect(find.text('Polimi'), findsWidgets);

          await tester.enterText(emailField, 'test_testone@polimi.it');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();

          final singupButtonStudent = find.byType(ElevatedButton);
          await tester.tap(singupButtonStudent);
          await Future.delayed(Duration(seconds: 5));
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(StudentHomePage), findsOneWidget);

          // Cleanup after test
          addTearDown(() async {
            await cleanUp(
              email: 'test_testone@polimi.it',
              password: '123456',
              firestoreService: FirestoreService(),
            );
          });
    });
    testWidgets('signup as a new company', (tester) async {await tester.pumpWidget(MyApp(user: null,));
          final typeSelectionButton = find.byType(TextButton);
          await tester.tap(typeSelectionButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          final companyButton = find.byType(ElevatedButton).at(1);
          await tester.tap(companyButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          expect(find.byType(SignUpCompany), findsOneWidget);

          //scroll down
          //await tester.drag(find.byType(Column), const Offset(0.0, -600));

          final singupButton = find.byType(ElevatedButton);
          await tester.ensureVisible(singupButton);

          //ATTENTION!
          //location picker has a textfield inside his widget
          //so it counts as 0 instance
          final locationField = find.byType(LocationPicker);
          final nameField = find.byType(TextField).at(1);
          final emailField = find.byType(TextField).at(2);
          final passwordField = find.byType(TextField).at(3);
          final webpageField = find.byType(TextField).at(4);

          await tester.enterText(locationField, 'Piazza Leonardo');
          await tester.pumpAndSettle();
          final firstOptionLocation = find.textContaining('Piazza Leonardo').at(1);
          await Future.delayed(Duration(seconds: 1));
          await tester.tap(firstOptionLocation);
          await tester.pumpAndSettle();

          await tester.enterText(nameField, 'test');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(emailField, 'test_testone@mail.it');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(webpageField, 'www.test.it');
          await Future.delayed(Duration(seconds: 2));

          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();

          final singupButtonCompany = find.byType(ElevatedButton);
          await tester.tap(singupButtonCompany);
          await Future.delayed(Duration(seconds: 5));
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(CompanyHomePage), findsOneWidget);

          // Cleanup after test
          addTearDown(() async {
            await cleanUp(
              email: 'test_testone@mail.it',
              password: '123456',
              firestoreService: FirestoreService(),
            );
          });
    });

    testWidgets('signup as a new university', (tester) async {await tester.pumpWidget(MyApp(user: null,));
          final typeSelectionButton = find.byType(TextButton);
          await tester.tap(typeSelectionButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          final universityButton = find.byType(ElevatedButton).at(2);
          await tester.tap(universityButton);
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 2));

          expect(find.byType(SignUpUniversity), findsOneWidget);

          //scroll down
          //await tester.drag(find.byType(Column), const Offset(0.0, -600));

          final singupButton = find.byType(ElevatedButton);
          await tester.ensureVisible(singupButton);

          //ATTENTION!
          //location picker has a textfield inside his widget
          //so it counts as 0 instance
          final locationField = find.byType(LocationPicker);
          final nameField = find.byType(TextField).at(1);
          final emailField = find.byType(TextField).at(2);
          final passwordField = find.byType(TextField).at(3);
          final webpageField = find.byType(TextField).at(4);

          await tester.enterText(locationField, 'Piazza Leonardo');
          await tester.pumpAndSettle();
          final firstOptionLocation = find.textContaining('Piazza Leonardo').at(1);
          await Future.delayed(Duration(seconds: 1));
          await tester.tap(firstOptionLocation);
          await tester.pumpAndSettle();

          await tester.enterText(nameField, 'test');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(emailField, 'test_testone@mail.it');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(passwordField, '123456');
          await Future.delayed(Duration(seconds: 2));

          await tester.enterText(webpageField, 'www.test.it');
          await Future.delayed(Duration(seconds: 2));

          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();

          final singupButtonUniversity = find.byType(ElevatedButton);
          await tester.tap(singupButtonUniversity);
          await Future.delayed(Duration(seconds: 5));
          await tester.pumpAndSettle();

          await Future.delayed(Duration(seconds: 5));
          expect(find.byType(UniversityHomePage), findsOneWidget);

          // Cleanup after test
          addTearDown(() async {
            await cleanUp(
              email: 'test_testone@mail.it',
              password: '123456',
              firestoreService: FirestoreService(),
            );
          });
    });
  });
}
