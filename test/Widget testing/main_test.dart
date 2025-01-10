import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter/material.dart';
import '../../lib/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:swe2/loading_page.dart';
import '../../lib/screens/authentication/signin.dart';

class MockUser extends Mock implements User {}
class MockFirebaseAuth extends Mock implements FirebaseAuth {}
class MockFirebaseMessaging extends Mock implements FirebaseMessaging {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Main App Tests', () {
    late MockFirebaseAuth mockFirebaseAuth;
    late MockFirebaseMessaging mockFirebaseMessaging;
    late User? mockUser;

    setUp(() async {
      mockFirebaseAuth = MockFirebaseAuth();
      mockFirebaseMessaging = MockFirebaseMessaging();
      mockUser = MockUser();

      // Initialize Firebase
      await Firebase.initializeApp();
    });

    testWidgets('renders LoadingPage when user is not null', (WidgetTester tester) async {
      when(mockFirebaseAuth.currentUser).thenReturn(mockUser);

      await tester.pumpWidget(MyApp(user: mockUser));
      await tester.pumpAndSettle();

      expect(find.byType(LoadingPage), findsOneWidget);
    });

    testWidgets('renders SignIn when user is null', (WidgetTester tester) async {
      when(mockFirebaseAuth.currentUser).thenReturn(null);

      await tester.pumpWidget(MyApp(user: null));
      await tester.pumpAndSettle();

      expect(find.byType(SignIn), findsOneWidget);
    });

    /*
    test('Firebase Messaging requests permission successfully', () async {
      when(mockFirebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      )).thenAnswer((_) async => NotificationSettings(authorizationStatus: AuthorizationStatus.authorized));

      final settings = await mockFirebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      expect(settings.authorizationStatus, AuthorizationStatus.authorized);
    });
    */
  });
}
