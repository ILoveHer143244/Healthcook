/// Sample data for the admin pages, so the UI can be built before the backend.
/// Later each list comes from the Node.js API (see backend/src/routes/admin.routes.js):
///   GET /api/admin/stats, /api/admin/users, /api/admin/recipes, /api/admin/logs
library;

enum UserStatus { active, inactive, banned }

class AdminUser {
  final String name;
  final String email;
  final UserStatus status;
  final DateTime joined;
  final int recipes; // recipes viewed / cooked
  final int scans;

  const AdminUser(this.name, this.email, this.status, this.joined, this.recipes, this.scans);

  String get statusLabel => switch (status) {
        UserStatus.active => 'Active',
        UserStatus.inactive => 'Inactive',
        UserStatus.banned => 'Banned',
      };
}

class AdminRecipe {
  final String name;
  final String category;
  final int minutes;
  final int calories;
  final String difficulty; // Easy | Medium | Hard
  final List<String> tags;
  final String image;

  const AdminRecipe(this.name, this.category, this.minutes, this.calories, this.difficulty, this.tags, this.image);

  String get imagePath => 'assets/images/recipes/$image';
}

enum LogLevel { info, success, warning }

class AdminLog {
  final DateTime time;
  final LogLevel level;
  final String event;
  final String source;
  final String user;

  const AdminLog(this.time, this.level, this.event, this.source, this.user);
}

/// One small number card ("8,421 Total Users  +12.4%").
class AdminStat {
  final String value;
  final String label;
  final String change; // "+12.4%" or "-12.4%"

  const AdminStat(this.value, this.label, this.change);

  bool get isDown => change.startsWith('-');
}

class TopRecipe {
  final String name;
  final int views;
  final int saves;
  final double rating;

  const TopRecipe(this.name, this.views, this.saves, this.rating);
}

class AdminDummyData {
  // ---- Signed-in admin (Settings) ----
  static const adminName = 'Admin';
  static const adminEmail = 'admin@healthcook.com';

  // ---- Dashboard ----
  static const dashboardStats = [
    AdminStat('8,421', 'Total Users', '+12.4%'),
    AdminStat('1,284', 'Recipes', '+12.4%'),
    AdminStat('2,047', 'Food Scans Today', '+12.4%'),
    AdminStat('3,198', 'Active Meal Plans', '-12.4%'),
  ];

  static const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];

  /// New sign-ups per month (User Growth line chart).
  static const monthlySignups = [300.0, 700.0, 580.0, 610.0, 820.0, 1080.0, 1060.0];

  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// New sign-ups per day this week (bar chart).
  static const dailySignups = [620.0, 500.0, 760.0, 840.0, 900.0, 1080.0, 880.0];

  // ---- Users ----
  static final users = [
    AdminUser('Cris Banquil', 'cris.banquil@email.com', UserStatus.active, DateTime(2026, 7, 1), 34, 128),
    AdminUser('Kimberly Sanchez', 'kimberlysanchez27@gmail.com', UserStatus.active, DateTime(2026, 8, 1), 7, 22),
    AdminUser('Arnz Belano', 'arnzbelano23@email.com', UserStatus.inactive, DateTime(2026, 6, 2), 67, 304),
    AdminUser('Cristian Tomboy', 'cristiantomboy100@email.com', UserStatus.active, DateTime(2026, 9, 8), 48, 10),
    AdminUser('Cris Herman', 'crisherman188@email.com', UserStatus.banned, DateTime(2026, 7, 22), 22, 104),
    AdminUser('Mia Santos', 'mia.santos@email.com', UserStatus.active, DateTime(2026, 10, 14), 15, 41),
    AdminUser('Carlos Reyes', 'carlos.reyes@email.com', UserStatus.active, DateTime(2026, 10, 30), 9, 17),
    AdminUser('Anna Lim', 'anna.lim@email.com', UserStatus.inactive, DateTime(2026, 11, 2), 3, 5),
  ];

  // ---- Recipes ----
  static const recipeCategories = ['Healthy Bowl', 'Smoothie', 'Salad', 'Soup', 'Dinner', 'Breakfast', 'Snack'];

  static const recipes = [
    AdminRecipe('Mediterranean Quinoa Bowl', 'Healthy Bowl', 25, 380, 'Easy', ['Vegetarian', 'High Protein'],
        'mediterranean_quinoa_bowl.jpg'),
    AdminRecipe('Avocado Buddha Bowl', 'Healthy Bowl', 20, 420, 'Easy', ['Vegan', 'High Fiber'], 'avocado_buddha_bowl.jpg'),
    AdminRecipe('Green Detox Smoothie', 'Smoothie', 5, 180, 'Easy', ['Vegan', 'Low Calorie'], 'green_detox_smoothie.jpg'),
    AdminRecipe('Ensaladang Talong', 'Salad', 15, 120, 'Easy', ['Vegetarian', 'Low Sodium'], 'ensaladang_talong.jpg'),
    AdminRecipe('Sinigang na Isda', 'Soup', 35, 210, 'Medium', ['Low Fat', 'High Protein'], 'sinigang_na_isda.jpg'),
    AdminRecipe('Grilled Salmon & Greens', 'Dinner', 30, 450, 'Medium', ['High Protein', 'Omega-3'],
        'grilled_salmon_greens.jpg'),
    AdminRecipe('Overnight Oats', 'Breakfast', 10, 300, 'Easy', ['Vegetarian', 'High Fiber'], 'overnight_oats.jpg'),
    AdminRecipe('Turon (Air-Fried)', 'Snack', 20, 190, 'Easy', ['Vegetarian'], 'turon_air_fried.jpg'),
  ];

  // ---- Analytics ----
  static const analyticsStats = [
    AdminStat('22.7K', 'Total Sessions', '+18.4%'),
    AdminStat('8m 34s', 'Avg. Session', '+3.1%'),
    AdminStat('8,657', 'Food Scans', '+31.2%'),
    AdminStat('3,198', 'Meal Plans Created', '-12.4%'),
  ];

  /// Users and sessions Jan-Jul (Growth Overview).
  static const monthlySessions = [1900.0, 2600.0, 3100.0, 2700.0, 3600.0, 4400.0, 5200.0];

  /// Feature Usage donut: % of total interactions.
  static const featureUsage = [
    ('Recipes', 38.0),
    ('Food Scanner', 27.0),
    ('Meal Planner', 19.0),
    ('Wellness', 11.0),
    ('Profile', 5.0),
  ];

  static const weeks = ['Week 1', 'Week 2', 'Week 3', 'Week 4', 'Week 5', 'Week 6'];

  /// User Retention: % of each cohort still active after Day 1 / Day 7 / Day 30.
  static const retention = [
    ('Day 1', [82.0, 79.0, 84.0, 81.0, 86.0, 85.0]),
    ('Day 7', [55.0, 52.0, 58.0, 57.0, 61.0, 60.0]),
    ('Day 30', [31.0, 29.0, 33.0, 34.0, 36.0, 38.0]),
  ];

  static const hours = ['12am', '3am', '6am', '9am', '12pm', '3pm', '6pm'];

  /// Average active users by time of day (Peak Activity Hours).
  static const activeByHour = [180.0, 70.0, 290.0, 780.0, 1080.0, 940.0, 1320.0];

  static const topRecipes = [
    TopRecipe('Mediterranean Quinoa Bowl', 4821, 1203, 4.9),
    TopRecipe('Green Detox Smoothie', 3920, 987, 4.8),
    TopRecipe('Avocado Buddha Bowl', 3541, 872, 4.7),
    TopRecipe('Grilled Salmon & Greens', 2934, 701, 4.8),
    TopRecipe('Overnight Oats', 2710, 654, 4.6),
  ];

  // ---- Logs ----
  static final logs = [
    AdminLog(DateTime(2026, 7, 7, 18, 42, 11), LogLevel.success, 'User login successful', 'Auth', 'mia.santos@email.com'),
    AdminLog(DateTime(2026, 7, 7, 18, 39, 3), LogLevel.warning, 'Failed login attempt (3rd try)', 'Auth', 'unknown'),
    AdminLog(DateTime(2026, 7, 7, 18, 34, 55), LogLevel.success, 'User login successful', 'Auth', 'carlos.reyes@email.com'),
    AdminLog(DateTime(2026, 7, 7, 18, 30, 22), LogLevel.success, 'Recipe updated', 'Recipes', 'admin@healthcook.com'),
    AdminLog(DateTime(2026, 7, 7, 18, 21, 7), LogLevel.info, 'New user registered', 'User', 'anna.lim@email.com'),
    AdminLog(DateTime(2026, 7, 7, 17, 58, 40), LogLevel.info, 'Food scan completed (5 ingredients)', 'Scan', 'mia.santos@email.com'),
    AdminLog(DateTime(2026, 7, 7, 17, 44, 12), LogLevel.warning, 'Scan confidence below 50%', 'Scan', 'carlos.reyes@email.com'),
    AdminLog(DateTime(2026, 7, 7, 17, 30, 5), LogLevel.info, 'Meal plan generated', 'Meal Plan', 'cris.banquil@email.com'),
    AdminLog(DateTime(2026, 7, 7, 16, 52, 49), LogLevel.success, 'Recipe approved by reviewer', 'Recipes', 'reviewer@healthcook.com'),
    AdminLog(DateTime(2026, 7, 7, 16, 15, 33), LogLevel.info, 'New user registered', 'User', 'kimberlysanchez27@gmail.com'),
    AdminLog(DateTime(2026, 7, 7, 15, 40, 18), LogLevel.warning, 'User banned for spam', 'User', 'crisherman188@email.com'),
    AdminLog(DateTime(2026, 7, 7, 14, 22, 9), LogLevel.success, 'User login successful', 'Auth', 'cris.banquil@email.com'),
    AdminLog(DateTime(2026, 7, 7, 13, 5, 51), LogLevel.info, 'Wellness content updated', 'Wellness', 'admin@healthcook.com'),
    AdminLog(DateTime(2026, 7, 7, 11, 48, 27), LogLevel.info, 'Food scan completed (3 ingredients)', 'Scan', 'arnzbelano23@email.com'),
    AdminLog(DateTime(2026, 7, 7, 10, 31, 14), LogLevel.warning, 'Password reset requested', 'Auth', 'cristiantomboy100@email.com'),
    AdminLog(DateTime(2026, 7, 7, 9, 12, 2), LogLevel.success, 'Staff account created', 'Staff', 'admin@healthcook.com'),
    AdminLog(DateTime(2026, 7, 7, 8, 0, 0), LogLevel.info, 'Daily backup finished', 'System', 'system'),
  ];
}
