import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/api_client.dart';
import 'package:healthcook/core/routes.dart';
import 'package:healthcook/main.dart';
import 'package:healthcook/models/user_profile.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A backend that says the saved login has expired.
class _ExpiredApi extends DemoApi {
  @override
  Future<UserProfile> profile() async => throw const ApiException('Please log in again.', statusCode: 401);
}

/// A backend that cannot be reached.
class _OfflineApi extends DemoApi {
  @override
  Future<UserProfile> profile() async => throw const ApiException('The server took too long to answer.');
}

void main() {
  setUp(() {
    ApiClient.token = null;
    Session.instance.signOut();
  });

  test('Stay logged in: the saved login opens the app', () async {
    SharedPreferences.setMockInitialValues({'login_token': 'saved-token'});
    HealthCookApi.instance = DemoApi();
    await Session.instance.restore();
    expect(Session.instance.user?.fullName, 'Cris Banquil');
    expect(ApiClient.token, 'saved-token');

    // Log out forgets it.
    Session.instance.signOut();
    expect((await SharedPreferences.getInstance()).getString('login_token'), isNull);
  });

  test('Stay logged in: an expired login is forgotten, an unreachable server keeps it for next time', () async {
    SharedPreferences.setMockInitialValues({'login_token': 'old-token'});
    HealthCookApi.instance = _OfflineApi();
    await Session.instance.restore();
    expect(Session.instance.user, isNull);
    expect((await SharedPreferences.getInstance()).getString('login_token'), 'old-token');

    HealthCookApi.instance = _ExpiredApi();
    await Session.instance.restore();
    expect(Session.instance.user, isNull);
    expect(ApiClient.token, isNull);
    expect((await SharedPreferences.getInstance()).getString('login_token'), isNull);
  });

  test('Start page after a browser refresh (or a typed address)', () {
    String start(String page, bool signedIn) => HealthCookApp.startPage(page, signedIn: signedIn);
    // Logged in: pages that need data from the page before open the app instead.
    expect(start(Routes.shell, true), Routes.shell);
    expect(start(Routes.cookingMode, true), Routes.shell);
    expect(start(Routes.login, true), Routes.shell);
    // Not logged in: the app pages open Login (phone) / the landing page (website).
    expect(start(Routes.shell, false), Routes.login);
    expect(start(Routes.register, false), Routes.register);
    expect(start('/no-such-page', false), Routes.login);
    // The admin panel and the public pages open as typed.
    expect(start(Routes.adminLogin, false), Routes.adminLogin);
    expect(start(Routes.landing, true), Routes.landing);
  });
}
