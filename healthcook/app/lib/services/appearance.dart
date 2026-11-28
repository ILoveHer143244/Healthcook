import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dark mode on or off (Profile > Dark Mode). Saved on the phone, so it stays after the app is closed.
///
/// Only the phone app has dark mode. In the browser (where the admin panel runs) the app always stays light.
class Appearance extends ChangeNotifier {
  Appearance._();
  static final Appearance instance = Appearance._();

  static const _key = 'dark_mode';

  /// False in the browser: the switch is not shown there.
  static bool get supported => !kIsWeb;

  bool _dark = false;
  bool get isDark => supported && _dark;

  /// Reads the saved choice. Called once in main() before the app starts.
  Future<void> load() async {
    if (!supported) return;
    try {
      _dark = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      _dark = false; // storage not available: start light
    }
  }

  Future<void> setDark(bool on) async {
    if (!supported || on == _dark) return;
    _dark = on;
    notifyListeners(); // main.dart switches the light / dark theme
    _redrawAllScreens();
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, on);
    } catch (_) {
      // Not saved (storage not available): it still changes until the app is closed.
    }
  }

  /// The screens read their colors from core/app_colors.dart when they are built. Widgets that did not change
  /// (const widgets) are normally not built again, so every screen that is open (also the other tabs and the
  /// screens under the current one) is marked to be built again with the new colors.
  void _redrawAllScreens() {
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }
}
