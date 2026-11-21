import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_config.dart';

class SettingsStore {
  const SettingsStore(this.preferences, this.dio);
  final SharedPreferences preferences;
  final Dio dio;
  String get baseUrl => dio.options.baseUrl;
  String get theme => preferences.getString('upig.theme') ?? 'dark';
  Future<void> saveTheme(String theme) async {
    if (!await preferences.setString('upig.theme', theme)) {
      throw const FormatException('Could not save your theme preference.');
    }
  }

  Future<void> saveServer(String input) async {
    final url = AppConfig.normalizeServerUrl(input);
    if (!await preferences.setString('upig.server', url)) {
      throw const FormatException('Could not save the server address.');
    }
    dio.options.baseUrl = url;
  }

  Future<void> resetServer() async {
    final url = AppConfig.baseUrl;
    if (!await preferences.remove('upig.server')) {
      throw const FormatException('Could not reset the server address.');
    }
    dio.options.baseUrl = url;
  }
}
