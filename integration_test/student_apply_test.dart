import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:your_app_name/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Student Apply Integration Test', () {
    testWidgets('Student applies to an internship successfully', (tester) async {
      // Launch the app
      app.main();
      await tester.pumpAndSettle();

      // Navigate to the student homepage
      final studentHomepageButton = find.text('Student Homepage');
      await tester.tap(studentHomepageButton);
      await tester.pumpAndSettle();

      // Navigate to internships
      final internshipTab = find.text('Internships');
      await tester.tap(internshipTab);
      await tester.pumpAndSettle();

      // Select an internship to apply for
      final applyButton = find.text('Apply'); // Adjust as needed
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      // Validate success
      expect(find.text('Application Successful'), findsOneWidget);

      // (Optional) Check backend or database updates
    });
  });
}
