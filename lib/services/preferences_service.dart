import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFirstRun = 'is_first_run';
  
  // Check if this is the first run
  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFirstRun) ?? true;
  }
  
  // Mark that the app has been run
  static Future<void> setFirstRunComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstRun, false);
    print('✅ First run flag set to false');
  }
  
  // Reset first run (for testing)
  static Future<void> resetFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstRun, true);
    print('🔄 First run flag reset to true');
  }
}
