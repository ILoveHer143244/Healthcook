import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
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

  static const _tokenKey = 'login_token';

  void signIn(UserProfile profile) {
    user = profile;
    healthVersion++;
    notifyListeners();
    final token = ApiClient.token;
    if (token != null) _saveToken(token);
  }

  /// Stay logged in: the login (the backend's token, valid 7 days) is saved on the phone / in the browser.
  /// Called once in main() before the app starts. When the token is no longer valid, the user logs in again.
  Future<void> restore() async {
    final String? saved;
    try {
      saved = (await SharedPreferences.getInstance()).getString(_tokenKey);
    } catch (_) {
      return; // storage not available
    }
    if (saved == null) return;
    ApiClient.token = saved;
    try {
      signIn(await HealthCookApi.instance.profile().timeout(const Duration(seconds: 8)));
    } on ApiException catch (e) {
      ApiClient.token = null;
      if (e.needsLogin) _saveToken(null); // expired: forget it
    } catch (_) {
      ApiClient.token = null; // server not reachable: log in again (the token is kept for next time)
    }
  }

  static Future<void> _saveToken(String? token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      token == null ? await prefs.remove(_tokenKey) : await prefs.setString(_tokenKey, token);
    } catch (_) {
      // not saved: the user logs in again next time
    }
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
    final hadToken = ApiClient.token != null;
    HealthCookApi.instance.logOut();
    if (hadToken) _saveToken(null);
    MealPlanStore.instance.clear();
    user = null;
    notifyListeners();
  }
}
