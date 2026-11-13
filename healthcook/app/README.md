# HealthCook app (Flutter: mobile + web + admin)

Target for the prototype: Android (you cannot build for iPhone on Windows).
This folder is already a Flutter package (pubspec.yaml, lib/, test/). It only lacks the android/ and web/
platform folders, which `flutter create` adds.

## First run
1. COMMIT everything to Git first.
2. In a terminal:

       cd app
       flutter create . --org com.healthcook --project-name healthcook --platforms=android,web
       flutter pub get
       flutter run

3. Run `git status`. `flutter create` should only ADD android/ and web/ files. If it replaced
   `lib/main.dart`, `test/widget_test.dart` or `pubspec.yaml`, restore them:

       git checkout -- lib/main.dart test/widget_test.dart pubspec.yaml

4. Red errors in VS Code right after opening are normal until `flutter pub get` has run once.
   Open the Command Palette and run "Dart: Restart Analysis Server" if they stay.

## What is in it
- lib/main.dart opens the Login screen. After login, go to Routes.shell ('/app'): the bottom navigation
  with Home, Recipe, Food Scan, Meal Plan, Wellness, Profile.
- lib/screens/ has one placeholder per Figma screen (auth, scan, recipes, meal_planner, wellness, profile, admin).
- lib/services/recipe_service.dart returns DUMMY data so you can build the screens first.
  Later, replace the inside of its methods with real calls to the Node.js API.
- lib/widgets/ has shared pieces: disclaimer banner, warning banner, confidence chip, empty state, day/meal picker.
- assets/images/ is for your logo and food images (declared in pubspec.yaml).

Add packages only when you need them, for example: `flutter pub add image_picker http provider`.
Use ONE codebase. Admin screens only appear for staff accounts (role from the login response).
This code has not been compiled by me. Paste the first error you see and it will be fixed.
