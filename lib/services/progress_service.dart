import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _keyPrefix = 'level_completed_';

  // Save level completion
  static Future<void> markLevelCompleted(String levelId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyPrefix$levelId', true);
  }

  // Check if level is completed
  static Future<bool> isLevelCompleted(String levelId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyPrefix$levelId') ?? false;
  }

  // Get all completed levels
  static Future<Set<String>> getCompletedLevels() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final completedLevels = <String>{};
    
    for (final key in keys) {
      if (key.startsWith(_keyPrefix) && prefs.getBool(key) == true) {
        completedLevels.add(key.replaceFirst(_keyPrefix, ''));
      }
    }
    
    return completedLevels;
  }

  // Clear all progress (for testing)
  static Future<void> clearAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    
    for (final key in keys) {
      if (key.startsWith(_keyPrefix)) {
        await prefs.remove(key);
      }
    }
  }
}
