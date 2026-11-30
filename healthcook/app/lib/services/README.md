How the app gets its data:

- healthcook_api.dart  Everything the screens ask the backend for (HealthCookApi.instance).
                       HttpHealthCookApi = the real Node.js backend, using core/api_client.dart.
- demo_api.dart        The same functions on the sample data (dummy_data.dart), no server needed:
                         flutter run --dart-define=DEMO=true
                       The widget tests use it too.
- session.dart         Who is logged in + their health profile. Recipe screens reload when it changes.
- meal_plan_store.dart The week's meal plan (loaded from / saved to the backend).
- appearance.dart      Dark Mode on/off (Profile), saved on the phone. The phone screens take their colors
                       from core/app_colors.dart, which follows it; the admin pages use core/theme.dart and stay light.
- dummy_data.dart      Sample content that has no backend yet (Wellness guides, ingredient pages, the sample scan).
- admin_dummy_data.dart Sample data for the admin pages.

The app never calls the Flask ML service directly; the backend does.
Backend address: core/api_client.dart (emulator default http://10.0.2.2:3000/api,
browser default http://localhost:3000/api,
a real phone: flutter run --dart-define=API_URL=http://<your PC's IP>:3000/api).
