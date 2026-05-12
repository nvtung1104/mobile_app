import '../models/session_result.dart';

class StorageService {
  // Placeholder for local storage functionality
  // Can be implemented with packages like shared_preferences or hive
  
  Future<void> saveResult(SessionResult result) async {
    // Save result to local storage
  }
  
  Future<List<SessionResult>> getHistory() async {
    // Get history from local storage
    return [];
  }
  
  Future<void> clearHistory() async {
    // Clear all history
  }
}
