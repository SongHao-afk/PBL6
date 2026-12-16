import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  const SettingsStore(this.preferences);
  final SharedPreferences preferences;
  String get theme => preferences.getString('upig.theme') ?? 'dark';
  Future<void> saveTheme(String theme) async {
    if (!await preferences.setString('upig.theme', theme)) {
      throw const FormatException('Could not save your theme preference.');
    }
  }
}
