import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/app_shell.dart';
import 'package:healthcook/core/routes.dart';
import 'package:healthcook/core/theme.dart';
import 'package:healthcook/models/ingredient.dart';
import 'package:healthcook/screens/recipes/cooking_mode_screen.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/meal_plan_store.dart';
import 'package:healthcook/services/session.dart';
import 'package:healthcook/widgets/profile_photo.dart';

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

  testWidgets('Home foods: a good food leads to how to cook it, a food to avoid says why', (tester) async {
    await openApp(tester);

    await tapText(tester, 'Ampalaya (Bitter Melon)');
    expect(find.text('Good for Diabetes'), findsOneWidget);
    expect(find.text('Why it helps'), findsOneWidget);
    expect(find.text('Lowers blood sugar naturally'), findsOneWidget);
    expect(find.text('How to cook Ampalaya'), findsOneWidget);
    expect(find.text('Bitter Melon Scramble'), findsOneWidget); // every recipe that uses it

    await tapText(tester, 'Ampalaya with Eggs');
    expect(find.textContaining('A classic Filipino home dish'), findsOneWidget); // the dish description
    await tapText(tester, 'Instructions');
    expect(find.textContaining('Slice the ampalaya'), findsOneWidget); // the cooking steps

    await goBack(tester); // recipe -> food page
    await goBack(tester); // food page -> Home
    await tapText(tester, 'Lechon (Roasted Pork)');
    expect(find.text('Limit this if you have Diabetes'), findsOneWidget);
    expect(find.text('Why to limit it'), findsOneWidget);
    expect(find.text('Dishes with Lechon'), findsOneWidget);
    expect(find.text('Lechon'), findsWidgets);
  });

  test('An ingredient from the backend (GET /api/ingredients/:id)', () {
    final i = Ingredient.fromJson({
      'id': 13,
      'name': 'ampalaya (bitter gourd)',
      'category': 'vegetables',
      'description': 'Bitter melon (ampalaya), a bumpy green vegetable with a bitter taste.',
      'nutritionNote': 'approximate - verify against PhilFCT/USDA',
      'allergens': <String>[],
      'per100g': {
        'calories': 17,
        'protein_g': 1,
        'carbs_g': 3.7,
        'fat_g': 0.17,
        'sugar_g': 1.95,
        'sodium_mg': 5,
        'fiber_g': 2.8
      },
      'recipes': [
        {'id': 7, 'name': 'Ampalaya with Eggs'},
      ],
    });
    expect(i.name, 'Ampalaya (bitter gourd)');
    expect(i.imagePath, 'assets/images/ingredients/ampalaya_bitter_gourd.png');
    expect(i.per100g!.calories, 17);
    expect(i.isApproximate, isTrue);
    expect(i.recipeIds, [7]);
    expect(Ingredient.fromJson({'id': 1, 'name': 'tilapia', 'per100g': null}).per100g, isNull); // no data yet
  });

  test('Cooking mode finds the time in a step', () {
    expect(CookingModeScreen.timeIn('Rub with salt, leave for 10 minutes, then rinse.'), const Duration(minutes: 10));
    expect(CookingModeScreen.timeIn('Simmer for 8-10 mins.'), const Duration(minutes: 8)); // the shorter time
    expect(CookingModeScreen.timeIn('Roast for 2 hours until crisp.'), const Duration(hours: 2));
    expect(CookingModeScreen.timeIn('Rest 30 seconds.'), const Duration(seconds: 30));
    expect(CookingModeScreen.timeIn('Season with pepper and serve.'), isNull);
    expect(CookingModeScreen.clock(const Duration(minutes: 9, seconds: 57)), '09:57');
    expect(CookingModeScreen.clock(const Duration(hours: 1, minutes: 30)), '1:30:00');
  });

  testWidgets('Start Cooking: ingredients checklist, steps with a timer, all done', (tester) async {
    await openApp(tester);
    await tapText(tester, 'Ampalaya (Bitter Melon)');
    await tapText(tester, 'Ampalaya with Eggs');
    await tapText(tester, 'Start Cooking');

    // Full screen (no bottom bar), ingredients first.
    expect(find.text('Before you start'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 of '), findsOneWidget);

    await tester.tap(find.text('Start step 1'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 5'), findsOneWidget);
    expect(find.textContaining('Start '), findsNothing); // no time in step 1, so no timer button
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();

    // Step 2 says "leave for 10 minutes": a 10:00 timer that counts down.
    await tester.tap(find.text('Start 10:00 timer'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('09:57'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('09:57'), findsOneWidget); // paused
    await tester.tap(find.text('Resume'));
    await tester.pump();

    // On the next step the running timer is shown at the top.
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 2 · 09:5'), findsOneWidget);

    // Closing with a timer running asks first.
    await tester.tap(find.byTooltip('Stop cooking'));
    await tester.pumpAndSettle();
    expect(find.text('Stop cooking?'), findsOneWidget);
    await tester.tap(find.text('Keep cooking'));
    await tester.pumpAndSettle();

    for (final label in ['Next step', 'Next step', 'Finish']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('All done – enjoy your meal!'), findsOneWidget);
    await tester.tap(find.byTooltip('Stop cooking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients List'), findsOneWidget); // back on the recipe
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });

  testWidgets('Recipe Library: ingredient information and recipe detail tabs', (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Recipe');

    await tapText(tester, 'Spring Onion');
    expect(find.text('Spring Onion Guide & Wellness Tips'), findsOneWidget);
    await tapText(tester, 'see more');
    await scrollTo(tester, find.text('Percent Daily Values based on a 2,000 calories diet.'));
    await goBack(tester);

    // View All: every ingredient, searchable, with its description.
    await tapText(tester, 'View All');
    expect(find.text('All Ingredients'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ampalaya');
    await tester.pumpAndSettle();
    expect(find.text('1 ingredients'), findsOneWidget);
    await tapText(tester, 'Ampalaya');
    expect(find.textContaining('Bitter melon (ampalaya), a bumpy green vegetable'), findsOneWidget); // the description
    await scrollTo(tester, find.text('Recipes with Ampalaya'));
    await tapText(tester, 'Ampalaya with Eggs'); // a recipe that uses it
    expect(find.text('Ingredients List'), findsOneWidget);
    await goBack(tester);
    await goBack(tester);
    await goBack(tester);

    await tapText(tester, 'Lechon');
    expect(find.textContaining('May not suit you:'), findsOneWidget);
    await tapText(tester, 'Instructions');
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
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Asian Chicken Lettuce Wraps')));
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

  testWidgets('Profile photo: the first letter without a photo, the photo after uploading, and remove it',
      (tester) async {
    await openApp(tester);
    await tapTab(tester, 'Profile');
    Finder inPhoto(Finder f) => find.descendant(of: find.byType(ProfilePhoto), matching: f);
    expect(inPhoto(find.text('C')), findsOneWidget);
    expect(find.text('Change photo'), findsOneWidget);

    // A photo saved (as "Change photo" does after picking one from the album) -> shown on the card.
    final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1,
      8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 248, 15, 4, 0, 9, 251, 3, 253, 227, 85,
      242, 156, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]);
    Session.instance.updateUser(await HealthCookApi.instance.uploadProfilePhoto(png, 'me.png'));
    await tester.pumpAndSettle();
    expect(inPhoto(find.byType(Image)), findsOneWidget);

    // With a photo: a pop-up to choose another one or remove it.
    await tapText(tester, 'Change photo');
    expect(find.text('Choose from album'), findsOneWidget);
    await tapText(tester, 'Remove photo');
    expect(find.text('Photo removed.'), findsOneWidget);
    expect(inPhoto(find.byType(Image)), findsNothing);
    expect(inPhoto(find.text('C')), findsOneWidget);
    expect(Session.instance.user!.photoVersion, isNull);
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
