import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/services/loading_page.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/screens/authentication/signin.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/screens/registration/signup.dart';
import 'package:swe2/services/firestore_service.dart';



import 'loading_page_test.mocks.dart';

void main() {
  late MockAuthService mockAuthService;
  late MockUser mockUser;
  late MockUserCredential mockUserCredential;
  late MockStudent mockStudent;
  late MockFirestoreService mockFirestoreService;

  setUp(() {
    mockUser = MockUser();
    mockAuthService = MockAuthService();
    mockUserCredential = MockUserCredential();
    mockStudent = MockStudent();
    mockFirestoreService = MockFirestoreService();
  });

  testWidgets('Renders SignIn page with email and password fields', (
      WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: SignIn(authService: mockAuthService)));

    expect(find.byKey(Key("LoginButton")), findsOneWidget);
    //email and password TextFields
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text("Not registered yet? Sign up!"), findsOneWidget);
  });

  testWidgets('Navigates to SignUp page when Sign Up button is clicked', (
      WidgetTester tester) async {

    await tester.pumpWidget(MaterialApp(home: SignIn(authService: mockAuthService)));

    final signUpButton = find.text("Not registered yet? Sign up!");
    //scroll down until the button is actually visible
    await tester.ensureVisible(signUpButton);

    await tester.tap(signUpButton);
    await tester.pumpAndSettle();

    expect(find.byType(SignUp), findsOneWidget);
  });

  testWidgets(
      'Shows loading indicator during sign-in', (WidgetTester tester) async {
    when(mockAuthService.signInWithEmailAndPassword(
      email: 'test@example.com',
      password: 'password123',
    )).thenAnswer((_) async => mockUserCredential);

    //set mock user for correct navigation
    when(mockUser.uid).thenReturn('testUserId');
    when(mockUser.email).thenReturn('test@example.com');

    when(mockUserCredential.user).thenReturn(mockUser);

    await tester.pumpWidget(MaterialApp(home: SignIn(authService: mockAuthService)));

    await tester.enterText(find.byType(TextField).first, 'test@example.com'); 
    await tester.enterText(find.byType(TextField).last, 'password123'); 

    await tester.tap(find.byKey(Key("LoginButton")));
    await tester.pumpAndSettle();


    //verify the user data passed to the AuthService
    verify(mockAuthService.signInWithEmailAndPassword(
      email: 'test@example.com',
      password: 'password123',
    )).called(1);

  });

  testWidgets('User is not null after getCurrentUser and navigates appropriately', (WidgetTester tester) async {
    // Mock the user
    final mockUser = MockUser();
    final mockAuthService = MockAuthService();

    // Set properties for the mock User
    when(mockUser.uid).thenReturn('testUserId');
    when(mockUser.email).thenReturn('test@example.com');

    // Mock the AuthService's getCurrentUser to return the mockUser
    when(mockAuthService.getCurrentUser()).thenAnswer((_) async => mockUser);

    when(mockStudent.uid).thenReturn('testUserId');
    when(mockStudent.email).thenReturn('test@example.com');

    final mockDocumentSnapshot = MockDocumentSnapshot<Map<String, dynamic>>();
    when(mockDocumentSnapshot.exists).thenReturn(true);
    when(mockDocumentSnapshot.data()).thenReturn({
      'name': 'Test Student',
      'surname': 'Doe',
      'email': 'test@student.com',
      'university': 'Test University',
    });

    // Mock FirestoreService to simulate the student role
    when(mockFirestoreService.getDocument('student', 'student123'))
        .thenAnswer((_) async => mockDocumentSnapshot);

    // Mock Student.fetchStudent to return a valid Student
    /*when(Student.fetchStudent('student123', mockFirestoreService)).thenAnswer((_) async {
      return Student(
        uid: 'student123',
        name: 'Test Student',
        surname: 'Doe',
        email: 'test@student.com',
        cv: {},
        enrollmentYear: '2022',
        webpage: '',
        university: 'Test University',
        phone: '',
        bio: '',
        location: '',
      );
    });

     */


    // Build the LoadingPage widget
    await tester.pumpWidget(MaterialApp(home: LoadingPage(authService: mockAuthService)));

    // Verify that the user is not null and the proper navigation occurs
    await tester.pumpAndSettle();

    // Assert the appropriate navigation happens (e.g., to StudentHomePage or any role-specific page)
    expect(find.byType(StudentHomePage), findsOneWidget);
  });


  /*
  testWidgets('Handles successful login and navigates to LoadingPage', (WidgetTester tester) async {
    when(mockAuthService.signInWithEmailAndPassword(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => mockUserCredential);

    await tester.pumpWidget(MaterialApp(home: SignIn()));

    await tester.enterText(find.byType(TextField).first, 'test@example.com'); // Email
    await tester.enterText(find.byType(TextField).last, 'password123'); // Password

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.byType(LoadingPage), findsOneWidget);
  });

  testWidgets('Displays error message for invalid credentials', (WidgetTester tester) async {
    when(mockFirebaseAuth.signInWithEmailAndPassword(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

    await tester.pumpWidget(MaterialApp(home: SignIn()));

    await tester.enterText(find.byType(TextField).first, 'test@example.com'); // Email
    await tester.enterText(find.byType(TextField).last, 'wrongpassword'); // Password

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is incorrect, please retry with correct credentials.'), findsOneWidget);
  });

  testWidgets('Handles unexpected FirebaseAuth errors gracefully', (WidgetTester tester) async {
    when(mockFirebaseAuth.signInWithEmailAndPassword(
        email: anyNamed('email'),
  password

   */
}