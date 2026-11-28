import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/app_shell.dart';
import 'package:healthcook/core/routes.dart';
import 'package:healthcook/core/theme.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/meal_plan_store.dart';
import 'package:healthcook/services/session.dart';

/// Opens the main app (bottom navigation) on a phone-sized screen, logged in on the demo data (no server).
Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 2745); // 412 x 915
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final api = DemoApi();
  HealthCookApi.instance = api;
  MealPlanStore.instance.clear();
  Session.instance.signIn(await api.login('cris@email.com', 'secret123'));
  await tester.pumpWidget(MaterialApp(theme: appTheme, routes: Routes.table, home: const AppShell()));
  await tester.pumpAndSettle();
}

/// Scrolls the page (down first, then up) until [finder] is on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final page = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
  for (final dy in [-200.0, 200.0]) {
    for (int i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await tester.drag(page, Offset(0, dy));
      await tester.pumpAndSettle();
    }
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
}

/// Scrolls to [finder] and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) => tapOn(tester, find.text(text));

Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(BottomNavigationBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) => tapOn(tester, find.byIcon(Icons.arrow_back_ios_new));

void main() {
  testWidgets('Home opens a recipe and the quick actions switch tabs', (tester) async {
    await openApp(tester);
    expect(find.text('Ready to cook something healthy and delicious?'), findsOneWidget);

    await tapText(tester, 'See more');
    await scrollTo(tester, find.text('Malunggay (Moringa)'));

    await tapText(tester, 'Asian Chicken Lettuce Wraps');
    expect(find.text('Ingredients List'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget); // the bar stays on detail pages

    await goBack(tester);
    await tapText(tester, 'Browse Recipes');
    expect(find.text('Recipe Library'), findsOneWidget);
  });

  testWidgets('Recipe Library: ingredient information and recipe detail tabs', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Recipe');

    await tapText(tester, 'Spring Onion');
    expect(find.text('Spring Onion Guide & Wellness Tips'), findsOneWidget);
    await tapText(tester, 'see more');
    await scrollTo(tester, find.text('Percent Daily Values based on a 2,000 calories diet.'));
    await goBack(tester);

    await tapText(tester, 'View All');
    await tapText(tester, 'Lechon');
    expect(find.textContaining('May not suit you:'), findsOneWidget);
    await tapText(tester, 'Start Cooking');
    expect(find.text('Instructions'), findsWidgets);
    await tapText(tester, 'Nutrition');
    expect(find.text('Nutrition per serving'), findsOneWidget);

    await tapText(tester, 'Add to Meal Plan');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Added to '), findsOneWidget);
  });

  testWidgets('Scanner: scan -> detected ingredients -> recipes', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Food Scan');
    expect(find.text('Scan Your Ingredients'), findsOneWidget);

    await tapText(tester, 'Take Photo');
    expect(find.text('5 Ingredients detected'), findsOneWidget);

    await tapText(tester, 'Get Recipes');
    expect(find.text('Recommended Recipes'), findsOneWidget);
    await scrollTo(tester, find.text('May not suit your health conditions'));

    await tapText(tester, 'Scan Another');
    expect(find.text('Scan Your Ingredients'), findsOneWidget);
  });

  testWidgets('Meal planner: auto-generate, remove and add', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Meal Plan');
    expect(find.text('Weekly Meal Planner'), findsOneWidget);

    await tapText(tester, 'Auto-Generate Plan');
    expect(find.byTooltip('Remove'), findsNWidgets(4));

    await tester.tap(find.byTooltip('Remove').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Add Snack');
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Asian Chicken Lettuce Wraps')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove'), findsNWidgets(4));
  });

  testWidgets('Wellness: category -> health risk -> food -> recipe', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Wellness');
    expect(find.text('Diabetes Wellness Guide'), findsOneWidget);

    await tapText(tester, 'High-Fiber Veggies');
    expect(find.text('High-Fiber Veggie Recipes'), findsOneWidget);
    await scrollTo(tester, find.text('Healthy Practices for Diabetes'));

    await tapOn(tester, find.textContaining('High Blood Pressure (Hypertension)'));
    expect(find.text('What is it?'), findsOneWidget);

    await tapText(tester, 'Oats');
    expect(find.text('Oatmeal'), findsOneWidget);
    expect(find.text('Back to High Blood Pressure'), findsOneWidget);

    await tapText(tester, 'Oatmeal Champorado');
    expect(find.text('Ingredients List'), findsOneWidget);
  });

  testWidgets('Profile: tabs, save changes, privacy and log out', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Profile');
    expect(find.text('Profile Settings'), findsOneWidget);
    expect(find.text('Cris Banquil'), findsOneWidget);

    // Personal: edit the first name and save; the top card changes.
    await tester.enterText(find.widgetWithText(TextField, 'Cris'), 'Juan');
    await tapText(tester, 'Save Changes');
    expect(find.text('Juan Banquil'), findsOneWidget);

    // Health Condition: page 2 of the pager, select an option.
    await tapText(tester, 'Health Condition');
    expect(find.text('Select your health condition'), findsOneWidget);
    await tapOn(tester, find.byIcon(Icons.chevron_right));
    await tapText(tester, 'Anemia');

    await tapText(tester, 'Allergies');
    expect(find.text('Select your food allergies'), findsOneWidget);
    await tapText(tester, 'Peanuts');

    await tapText(tester, 'Diet Preference');
    await tapText(tester, 'Vegan');

    // Notification: turn one switch off.
    await tapText(tester, 'Notification');
    await tapText(tester, 'Water Reminder');
    expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Water Reminder')).value, isFalse);

    await tapText(tester, 'Privacy & Security');
    expect(find.text('Privacy and security'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, 'Personal');
    await tapText(tester, 'Log Out');
    await tester.tap(find.widgetWithText(TextButton, 'Log Out').last);
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsNothing);
  });
}
