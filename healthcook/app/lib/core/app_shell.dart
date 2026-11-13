import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/recipes/recipe_library_screen.dart';
import '../screens/scan/scan_screen.dart';
import '../screens/meal_planner/meal_planner_screen.dart';
import '../screens/wellness/wellness_guide_screen.dart';
import '../screens/profile/profile_screen.dart';

/// Bottom navigation: Home, Recipe, Food Scan, Meal Plan, Wellness, Profile.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    RecipeLibraryScreen(),
    ScanScreen(),
    MealPlannerScreen(),
    WellnessGuideScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recipe'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt_outlined), label: 'Food Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), label: 'Meal Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wellness'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
