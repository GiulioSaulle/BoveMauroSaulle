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
      //initialize the integration test binding
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();

      //group of tests for sign-up functionality
      group('sign up', (){
            //setup executed once to initialize firebase
            setUpAll(() async {
                  await Firebase.initializeApp(
                        options: DefaultFirebaseOptions.currentPlatform,
                  );
            });

            //test: sign-up as a new student
            testWidgets('signup as a new student', (tester) async {
                  //load the main app
                  await tester.pumpWidget(MyApp(user: null,));

                  //navigate to student sign-up page
                  final typeSelectionButton = find.byType(TextButton);
                  await tester.tap(typeSelectionButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  final studentButton = find.byType(ElevatedButton).at(0);
                  await tester.tap(studentButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  //verify navigation to SignUpStudent page
                  expect(find.byType(SignUpStudent), findsOneWidget);

                  //fill out the sign-up form for a student
                  final locationField = find.byType(LocationPicker);
                  final nameField = find.byType(TextField).at(1);
                  final surnameField = find.byType(TextField).at(2);
                  final universityField = find.byType(TextField).at(3);
                  final emailField = find.byType(TextField).at(4);
                  final passwordField = find.byType(TextField).at(5);

                  //select location
                  await tester.enterText(locationField, 'Piazzale Milano');
                  await tester.pumpAndSettle();
                  FocusManager.instance.primaryFocus?.unfocus();
                  final firstOptionLocation = find.textContaining('Piazzale Milano').at(1);
                  await Future.delayed(Duration(seconds: 1));
                  await tester.tap(firstOptionLocation);
                  await tester.pumpAndSettle();

                  //fill other details
                  await tester.enterText(nameField, 'test');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(surnameField, 'testone');
                  await Future.delayed(Duration(seconds: 2));

                  //unfocus any active input field
                  FocusManager.instance.primaryFocus?.unfocus();
                  await tester.pumpAndSettle();

                  //select university
                  await tester.tap(universityField);
                  await tester.enterText(universityField, 'Poli');
                  await Future.delayed(Duration(seconds: 6));
                  final firstOptionUniversity = find.textContaining('Polimi').first;
                  await Future.delayed(Duration(seconds: 6));
                  await tester.tap(firstOptionUniversity);

                  await tester.enterText(emailField, 'test_testone@polimi.it');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(passwordField, '123456');
                  await Future.delayed(Duration(seconds: 2));

                  //unfocus any active input field
                  FocusManager.instance.primaryFocus?.unfocus();
                  await tester.pumpAndSettle();

                  //submit the sign-up form
                  final singupButtonStudent = find.byType(ElevatedButton);
                  await tester.tap(singupButtonStudent);
                  await Future.delayed(Duration(seconds: 5));
                  await tester.pumpAndSettle();

                  //verify navigation to StudentHomePage
                  await Future.delayed(Duration(seconds: 5));
                  expect(find.byType(StudentHomePage), findsOneWidget);

                  //cleanup after test
                  addTearDown(() async {
                        await cleanUp(
                              email: 'test_testone@polimi.it',
                              password: '123456',
                              firestoreService: FirestoreService(),
                        );
                  });
            });

            //test:sign-up as a new company
            testWidgets('signup as a new company', (tester) async {
                  await tester.pumpWidget(MyApp(user: null,));

                  //navigate to company sign-up  page
                  final typeSelectionButton = find.byType(TextButton);
                  await tester.tap(typeSelectionButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  final companyButton = find.byType(ElevatedButton).at(1);
                  await tester.tap(companyButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  //verify navigation to SignUpCompany page
                  expect(find.byType(SignUpCompany), findsOneWidget);

                  //fill out the sign-up form for a company
                  final locationField = find.byType(LocationPicker);
                  final nameField = find.byType(TextField).at(1);
                  final emailField = find.byType(TextField).at(2);
                  final passwordField = find.byType(TextField).at(3);
                  final webpageField = find.byType(TextField).at(4);

                  //select location
                  await tester.enterText(locationField, 'Piazza Leonardo');
                  await tester.pumpAndSettle();
                  final firstOptionLocation = find.textContaining('Piazza Leonardo').at(1);
                  await Future.delayed(Duration(seconds: 1));
                  await tester.tap(firstOptionLocation);
                  await tester.pumpAndSettle();

                  //fill other details
                  await tester.enterText(nameField, 'test');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(emailField, 'test_testone@mail.it');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(passwordField, '123456');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(webpageField, 'www.test.it');
                  await Future.delayed(Duration(seconds: 2));

                  //unfocus any active input field
                  FocusManager.instance.primaryFocus?.unfocus();
                  await tester.pumpAndSettle();

                  //submit the sign-up form
                  final singupButtonCompany = find.byType(ElevatedButton);
                  await tester.tap(singupButtonCompany);
                  await Future.delayed(Duration(seconds: 5));
                  await tester.pumpAndSettle();

                  //verify navigation to CompanyHomePage
                  await Future.delayed(Duration(seconds: 5));
                  expect(find.byType(CompanyHomePage), findsOneWidget);

                  //cleanup after test
                  addTearDown(() async {
                        await cleanUp(
                              email: 'test_testone@mail.it',
                              password: '123456',
                              firestoreService: FirestoreService(),
                        );
                  });
            });

            //test: sign-up as a new university
            testWidgets('signup as a new university', (tester) async {
                  await tester.pumpWidget(MyApp(user: null,));

                  //navigate to university sign-up page
                  final typeSelectionButton = find.byType(TextButton);
                  await tester.tap(typeSelectionButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  final universityButton = find.byType(ElevatedButton).at(2);
                  await tester.tap(universityButton);
                  await tester.pumpAndSettle();
                  await Future.delayed(Duration(seconds: 2));

                  //verify navigation to SignUpUniversity page
                  expect(find.byType(SignUpUniversity), findsOneWidget);

                  //fill out the sign-up form for a university
                  final locationField = find.byType(LocationPicker);
                  final nameField = find.byType(TextField).at(1);
                  final emailField = find.byType(TextField).at(2);
                  final passwordField = find.byType(TextField).at(3);
                  final webpageField = find.byType(TextField).at(4);

                  //select location
                  await tester.enterText(locationField, 'Piazza Leonardo');
                  await tester.pumpAndSettle();
                  final firstOptionLocation = find.textContaining('Piazza Leonardo').at(1);
                  await Future.delayed(Duration(seconds: 1));
                  await tester.tap(firstOptionLocation);
                  await tester.pumpAndSettle();

                  //fill other details
                  await tester.enterText(nameField, 'test');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(emailField, 'test_testone@mail.it');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(passwordField, '123456');
                  await Future.delayed(Duration(seconds: 2));

                  await tester.enterText(webpageField, 'www.test.it');
                  await Future.delayed(Duration(seconds: 2));

                  //unfocus any active input field
                  FocusManager.instance.primaryFocus?.unfocus();
                  await tester.pumpAndSettle();

                  //submit the sign-up form
                  final singupButtonUniversity = find.byType(ElevatedButton);
                  await tester.tap(singupButtonUniversity);
                  await Future.delayed(Duration(seconds: 5));
                  await tester.pumpAndSettle();

                  //verify navigation to UniversityHomePage
                  await Future.delayed(Duration(seconds: 5));
                  expect(find.byType(UniversityHomePage), findsOneWidget);

                  //cleanup after test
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
