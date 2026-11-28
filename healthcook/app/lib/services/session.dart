import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import 'healthcook_api.dart';
import 'meal_plan_store.dart';

/// Who is logged in, and their health choices. Screens listen to it:
/// when the health profile changes, [healthVersion] goes up and the recipe screens load again
/// (the backend's warnings depend on the user's conditions, allergies and diet).
class Session extends ChangeNotifier {
  Session._();
  static final Session instance = Session._();

  UserProfile? user;
  int healthVersion = 0;

  HealthProfile get health => user?.health ?? const HealthProfile();

  void signIn(UserProfile profile) {
    user = profile;
    healthVersion++;
    notifyListeners();
  }

  void updateUser(UserProfile profile) {
    user = profile;
    notifyListeners();
  }

  void updateHealth(HealthProfile h) {
    user = user?.copyWith(health: h, healthConsent: true);
    healthVersion++;
    notifyListeners();
  }

  /// healthVersion is not changed here: the screens are closing, and reloading them without a login
  /// would only get "Not logged in" answers. The next signIn makes them load again.
  void signOut() {
    HealthCookApi.instance.logOut();
    MealPlanStore.instance.clear();
    user = null;
    notifyListeners();
  }
}
