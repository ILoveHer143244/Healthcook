import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/routes.dart';
import 'package:healthcook/core/theme.dart';
import 'package:healthcook/services/admin_dummy_data.dart';

/// Opens the admin Sign in page in a browser-sized window.
Future<void> openAdmin(WidgetTester tester, {Size size = const Size(1440, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: appTheme, routes: Routes.table, initialRoute: Routes.adminLogin));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) => tap(tester, find.text(text));

void main() {
  testWidgets('Admin: sign in and visit every page from the sidebar', (tester) async {
    await openAdmin(tester);
    expect(find.text('SYSTEM ADMINISTRATOR'), findsOneWidget);

    await tapText(tester, 'Sign in');
    expect(find.text('Overview of HealthCook System'), findsOneWidget);
    expect(find.text('Recent Signups'), findsOneWidget);

    // Users: search, filter chip, delete.
    await tapText(tester, 'Users');
    expect(find.text('ALL (8)'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'mia');
    await tester.pumpAndSettle();
    expect(find.text('Mia Santos'), findsOneWidget);
    expect(find.text('Cris Banquil'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tapText(tester, 'BANNED (1)');
    expect(find.text('Cris Herman'), findsOneWidget);
    await tap(tester, find.byTooltip('Delete Cris Herman'));
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('ALL (7)'), findsOneWidget);

    // Add Staff: passwords must match, then back to Users.
    await tapText(tester, 'ADD STAFF');
    expect(find.text('Add Staff Account'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Juan Dela Cruz');
    await tester.enterText(fields.at(1), 'juan@healthcook.com');
    await tester.enterText(fields.at(2), 'Temp12345');
    await tester.enterText(fields.at(3), 'Different1');
    await tap(tester, find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Create Account');
    expect(find.text('The passwords do not match.'), findsOneWidget);
    await tester.enterText(fields.at(3), 'Temp12345');
    await tapText(tester, 'Create Account');
    expect(find.text('Total Register Users'), findsOneWidget);

    // Recipe: category chip.
    await tapText(tester, 'Recipe');
    await tapText(tester, 'Smoothie');
    expect(find.text('Green Detox Smoothie'), findsOneWidget);
    expect(find.text('Overnight Oats'), findsNothing);

    // Analytics.
    await tapText(tester, 'Analytics');
    expect(find.text('Feature Usage'), findsOneWidget);
    await tester.ensureVisible(find.text('Top Performing Recipes'));
    expect(find.text('Mediterranean Quinoa Bowl'), findsOneWidget);

    // Logs: page 2, then only warnings.
    await tapText(tester, 'Logs');
    expect(find.text('User login successful'), findsWidgets);
    await tapText(tester, '2');
    expect(find.text('Meal plan generated'), findsOneWidget);
    await tap(tester, find.byType(DropdownButton<LogLevel?>));
    await tester.tap(find.text('Warning').last);
    await tester.pumpAndSettle();
    expect(find.text('User login successful'), findsNothing);
    expect(find.text('Failed login attempt (3rd try)'), findsOneWidget);

    // Settings.
    await tapText(tester, 'Settings');
    expect(find.text('admin@healthcook.com'), findsOneWidget);
    await tapText(tester, 'Save Changes');
    expect(find.text('Changes saved.'), findsOneWidget);

    // Log out.
    await tapText(tester, 'Log out');
    await tester.tap(find.widgetWithText(TextButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(find.text('SYSTEM ADMINISTRATOR'), findsOneWidget);
  });

  testWidgets('Admin pages fit a narrow window (sidebar becomes a menu)', (tester) async {
    await openAdmin(tester, size: const Size(420, 860));
    await tapText(tester, 'Sign in');
    expect(find.text('Overview of HealthCook System'), findsOneWidget);

    for (final page in ['Users', 'Recipe', 'Analytics', 'Logs', 'Settings', 'Dashboard']) {
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(Drawer), matching: find.text(page)));
      await tester.pumpAndSettle();
      // Scroll to the bottom so every part of the page is laid out (an overflow fails the test).
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
    }
  });
}
