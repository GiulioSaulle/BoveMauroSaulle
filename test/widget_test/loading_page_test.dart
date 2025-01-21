import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/models/student.dart';
import 'package:swe2/screens/authentication/signin.dart';
import 'package:swe2/services/loading_page.dart';
import 'package:swe2/screens/home/student_homepage.dart';
import 'package:swe2/services/auth_service.dart';
import 'package:swe2/services/firestore_service.dart';
import 'package:swe2/services/notification_services/messaging_service.dart';

@GenerateNiceMocks([MockSpec<AuthService>()])
@GenerateNiceMocks([MockSpec<FirestoreService>()])
@GenerateNiceMocks([MockSpec<MessagingService>()])
@GenerateNiceMocks([MockSpec<User>()])
@GenerateNiceMocks([MockSpec<DocumentSnapshot>()])
@GenerateNiceMocks([MockSpec<UserCredential>()])
@GenerateNiceMocks([MockSpec<Student>()])
import 'loading_page_test.mocks.dart';


 main() async {
   late TestWidgetsFlutterBinding binding;
   late MockAuthService mockAuthService;
   late MockFirestoreService mockFirestoreService;
   late MockMessagingService mockMessagingService;
   late MockDocumentSnapshot mockDocumentSnapshot;
   late MockUser mockUser;


   setUp(() {
     binding = TestWidgetsFlutterBinding.ensureInitialized();
     mockAuthService = MockAuthService();
     mockFirestoreService = MockFirestoreService();
     mockMessagingService = MockMessagingService();
     mockDocumentSnapshot = MockDocumentSnapshot();
     mockUser = MockUser();
     when(mockUser.uid).thenReturn('testUserId');
     when(mockUser.email).thenReturn('test@example.com');
   });

  testWidgets('MyApp shows circular indicator if user is null', (WidgetTester tester) async {
    when(mockAuthService.getCurrentUser()).thenAnswer((_) async => null);

    await tester.pumpWidget(
      MaterialApp(
        home: LoadingPage(authService: mockAuthService, firestoreService: MockFirestoreService()),
      ),
    );

    expect(find.byType(LoadingPage), findsOneWidget);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

   testWidgets('Redirects to StudentHomePage when user is a student', (WidgetTester tester) async {
     final mockUser = MockUser();

     when(mockUser.uid).thenReturn('student123');
     when(mockAuthService.getCurrentUser()).thenAnswer((_) async => mockUser);
     final mockDocumentSnapshot = MockDocumentSnapshot<Map<String, dynamic>>();
     when(mockFirestoreService.getDocument('student', 'student123'))
         .thenAnswer((_) async => mockDocumentSnapshot);
     when(mockDocumentSnapshot.exists).thenReturn(true);


     await tester.pumpWidget(MaterialApp(home: LoadingPage(authService: mockAuthService, firestoreService: MockFirestoreService(),)));

     await tester.pumpAndSettle();

     expect(find.byType(StudentHomePage), findsOneWidget);
   });



}
