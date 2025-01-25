import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:swe2/firebase_options.dart';
import 'package:swe2/main.dart';
import 'package:swe2/screens/home/company_homepage.dart';
import 'package:swe2/screens/internship/internship_company/internship_creation.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('internship CV collection company interaction', () {
    setUpAll(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    });

    testWidgets('Navigates through internship creation', (tester) async {
      await tester.pumpWidget(MyApp(user: null,));

      final emailField = find.byType(TextField).at(0);
      final passwordField = find.byType(TextField).at(1);
      final loginButton = find.byType(ElevatedButton);

      await tester.enterText(emailField, 'informatics@mail.it');
      await Future.delayed(Duration(seconds: 2));
      await tester.enterText(passwordField, '123456');
      await Future.delayed(Duration(seconds: 2));
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final menuIcon = find.byIcon(Icons.menu);
      await tester.tap(menuIcon);
      await tester.pumpAndSettle();

      final notificationIcon = find.byIcon(Icons.notifications);
      await tester.tap(notificationIcon);
      await tester.pumpAndSettle();

      await Future.delayed(Duration(seconds: 2));


      final Matches = find.text('Matches').first;
      expect(Matches, findsOneWidget);
      await tester.tap(Matches);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final viewMatchedStudents = find.text('Tap to view matched students').first;
      expect(viewMatchedStudents, findsOneWidget);
      await tester.tap(viewMatchedStudents);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final studentIcon = find.byIcon(Icons.person).first;
      await tester.tap(studentIcon);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));


      final inviteToInternship = find.text('Invite to Internship').first;
      expect(inviteToInternship, findsOneWidget);
      await tester.tap(inviteToInternship);
      await tester.pumpAndSettle();
      await Future.delayed(Duration(seconds: 2));

      final CVcollection = find.text('CVcollection').first;
      expect(CVcollection, findsOneWidget);
      await tester.tap(CVcollection);
      await tester.pumpAndSettle();

    });

  });
}