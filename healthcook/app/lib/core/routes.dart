import 'package:flutter/material.dart';
import 'app_shell.dart';
import 'theme.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/onboarding_conditions_screen.dart';
import '../screens/auth/onboarding_allergies_screen.dart';
import '../screens/auth/onboarding_preferences_screen.dart';
import '../screens/auth/consent_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/change_password_screen.dart';
import '../screens/auth/terms_privacy_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/landing/landing_screen.dart';
import '../screens/scan/scan_screen.dart';
import '../screens/scan/scanning_screen.dart';
import '../screens/scan/detected_ingredients_screen.dart';
import '../screens/scan/recipe_matches_screen.dart';
import '../screens/recipes/recipe_library_screen.dart';
import '../screens/recipes/recipe_detail_screen.dart';
import '../screens/recipes/cooking_mode_screen.dart';
import '../screens/recipes/saved_recipes_screen.dart';
import '../screens/recipes/ingredient_detail_screen.dart';
import '../screens/recipes/ingredient_list_screen.dart';
import '../screens/meal_planner/meal_planner_screen.dart';
import '../screens/meal_planner/shopping_list_screen.dart';
import '../screens/wellness/wellness_guide_screen.dart';
import '../screens/wellness/organ_detail_screen.dart';
import '../screens/wellness/condition_detail_screen.dart';
import '../screens/wellness/health_category_screen.dart';
import '../screens/wellness/wellness_food_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/profile_health_screen.dart';
import '../screens/profile/privacy_security_screen.dart';
import '../screens/profile/help_support_screen.dart';
import '../screens/admin/admin_login_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/admin/admin_staff_screen.dart';
import '../screens/admin/admin_add_staff_screen.dart';
import '../screens/admin/admin_recipes_screen.dart';
import '../screens/admin/admin_recipe_form_screen.dart';
import '../screens/admin/admin_ingredients_screen.dart';
import '../screens/admin/admin_wellness_screen.dart';
import '../screens/admin/admin_review_queue_screen.dart';
import '../screens/admin/admin_analytics_screen.dart';
import '../screens/admin/admin_logs_screen.dart';
import '../screens/admin/admin_settings_screen.dart';

class Routes {
  /// Main screen with the bottom navigation (after login).
  static const shell = '/app';

  /// Website start page ("Food Your Way"). The phone app starts on [login].
  static const landing = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const onboardingConditions = '/onboarding-conditions';
  static const onboardingAllergies = '/onboarding-allergies';
  static const onboardingPreferences = '/onboarding-preferences';
  static const consent = '/consent';
  static const forgotPassword = '/forgot-password';
  static const changePassword = '/change-password';
  static const termsPrivacy = '/terms-privacy';
  static const home = '/home';
  static const scan = '/scan';
  static const scanning = '/scanning';
  static const detectedIngredients = '/detected-ingredients';
  static const recipeMatches = '/recipe-matches';
  static const recipeLibrary = '/recipe-library';
  static const recipeDetail = '/recipe-detail';
  static const cookingMode = '/cooking-mode';
  static const savedRecipes = '/saved-recipes';
  static const ingredientDetail = '/ingredient-detail';
  static const ingredientList = '/ingredients';
  static const mealPlanner = '/meal-planner';
  static const shoppingList = '/shopping-list';
  static const wellnessGuide = '/wellness-guide';
  static const organDetail = '/organ-detail';
  static const conditionDetail = '/condition-detail';
  static const healthCategory = '/health-category';
  static const wellnessFood = '/wellness-food';
  static const profile = '/profile';
  static const profileHealth = '/profile-health';
  static const privacySecurity = '/privacy-security';
  static const helpSupport = '/help-support';
  static const adminLogin = '/admin-login';
  static const adminDashboard = '/admin-dashboard';
  static const adminUsers = '/admin-users';
  static const adminStaff = '/admin-staff';
  static const adminAddStaff = '/admin-add-staff';
  static const adminRecipes = '/admin-recipes';
  static const adminRecipeForm = '/admin-recipe-form';
  static const adminIngredients = '/admin-ingredients';
  static const adminWellness = '/admin-wellness';
  static const adminReviewQueue = '/admin-review-queue';
  static const adminAnalytics = '/admin-analytics';
  static const adminLogs = '/admin-logs';
  static const adminSettings = '/admin-settings';

  /// The admin panel always stays light, also when the user turned on Dark Mode in this browser.
  static Widget _light(Widget page) => Theme(data: appTheme, child: page);

  static final Map<String, WidgetBuilder> table = {
    shell: (_) => const AppShell(),
    landing: (_) => const LandingScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    onboardingConditions: (_) => const OnboardingConditionsScreen(),
    onboardingAllergies: (_) => const OnboardingAllergiesScreen(),
    onboardingPreferences: (_) => const OnboardingPreferencesScreen(),
    consent: (_) => const ConsentScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    changePassword: (_) => const ChangePasswordScreen(),
    termsPrivacy: (_) => const TermsPrivacyScreen(),
    home: (_) => const HomeScreen(),
    scan: (_) => const ScanScreen(),
    scanning: (_) => const ScanningScreen(),
    detectedIngredients: (_) => const DetectedIngredientsScreen(),
    recipeMatches: (_) => const RecipeMatchesScreen(),
    recipeLibrary: (_) => const RecipeLibraryScreen(),
    recipeDetail: (_) => const RecipeDetailScreen(),
    cookingMode: (_) => const CookingModeScreen(),
    savedRecipes: (_) => const SavedRecipesScreen(),
    ingredientDetail: (_) => const IngredientDetailScreen(),
    ingredientList: (_) => const IngredientListScreen(),
    mealPlanner: (_) => const MealPlannerScreen(),
    shoppingList: (_) => const ShoppingListScreen(),
    wellnessGuide: (_) => const WellnessGuideScreen(),
    organDetail: (_) => const OrganDetailScreen(),
    conditionDetail: (_) => const ConditionDetailScreen(),
    healthCategory: (_) => const HealthCategoryScreen(),
    wellnessFood: (_) => const WellnessFoodScreen(),
    profile: (_) => const ProfileScreen(),
    profileHealth: (_) => const ProfileHealthScreen(),
    privacySecurity: (_) => const PrivacySecurityScreen(),
    helpSupport: (_) => const HelpSupportScreen(),
    adminLogin: (_) => _light(const AdminLoginScreen()),
    adminDashboard: (_) => _light(const AdminDashboardScreen()),
    adminUsers: (_) => _light(const AdminUsersScreen()),
    adminStaff: (_) => _light(const AdminStaffScreen()),
    adminAddStaff: (_) => _light(const AdminAddStaffScreen()),
    adminRecipes: (_) => _light(const AdminRecipesScreen()),
    adminRecipeForm: (_) => _light(const AdminRecipeFormScreen()),
    adminIngredients: (_) => _light(const AdminIngredientsScreen()),
    adminWellness: (_) => _light(const AdminWellnessScreen()),
    adminReviewQueue: (_) => _light(const AdminReviewQueueScreen()),
    adminAnalytics: (_) => _light(const AdminAnalyticsScreen()),
    adminLogs: (_) => _light(const AdminLogsScreen()),
    adminSettings: (_) => _light(const AdminSettingsScreen()),
  };
}
