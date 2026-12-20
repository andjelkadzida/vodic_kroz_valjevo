import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../preference_keys.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  bool _disposed = false;
  int _revision = 0;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    final revision = _revision;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(PreferenceKeys.themeMode);
    final ThemeMode mode;
    switch (saved) {
      case null:
      case 'system':
        mode = ThemeMode.system;
        break;
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      default:
        throw FormatException('Invalid saved theme mode: $saved');
    }
    if (!_disposed && revision == _revision) _apply(mode);
  }

  Future<void> select(ThemeMode mode) async {
    final revision = ++_revision;
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(PreferenceKeys.themeMode, mode.name)) {
      throw StateError('Saving the theme mode failed.');
    }
    if (!_disposed && revision == _revision) _apply(mode);
  }

  void _apply(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>()?.notifier;
}
