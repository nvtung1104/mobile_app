import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_record.dart';

class HistoryService {
  static const String _historyKey = 'quiz_history';
  static const int _maxHistoryRecords = 100; // Giới hạn 100 records

  // Lưu history record mới
  Future<void> saveHistoryRecord(HistoryRecord record) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Lấy history hiện tại
      List<HistoryRecord> history = await getHistory();
      
      // Thêm record mới vào đầu list
      history.insert(0, record);
      
      // Giới hạn số lượng records
      if (history.length > _maxHistoryRecords) {
        history = history.sublist(0, _maxHistoryRecords);
      }
      
      // Convert sang JSON và lưu
      final jsonList = history.map((r) => r.toJson()).toList();
      await prefs.setString(_historyKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving history: $e');
    }
  }

  // Lấy toàn bộ history
  Future<List<HistoryRecord>> getHistory() async {
    try {
      // ✅ Tự động xóa lịch sử cũ hơn 7 ngày trước khi load
      await _autoCleanOldHistory();
      
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_historyKey);
      
      if (jsonString == null) return [];
      
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => HistoryRecord.fromJson(json)).toList();
    } catch (e) {
      print('Error loading history: $e');
      return [];
    }
  }

  // ✅ Tự động xóa lịch sử cũ hơn 7 ngày (chạy tự động)
  Future<void> _autoCleanOldHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_historyKey);
      
      if (jsonString == null) return;
      
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final allHistory = jsonList.map((json) => HistoryRecord.fromJson(json)).toList();
      
      // Lọc chỉ giữ lại lịch sử trong vòng 7 ngày
      final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
      final filteredHistory = allHistory
          .where((record) => record.completedAt.isAfter(cutoffDate))
          .toList();
      
      // Chỉ lưu lại nếu có thay đổi
      if (filteredHistory.length != allHistory.length) {
        final jsonListFiltered = filteredHistory.map((r) => r.toJson()).toList();
        await prefs.setString(_historyKey, jsonEncode(jsonListFiltered));
        print('✅ Auto-cleaned old history: ${allHistory.length - filteredHistory.length} records removed');
      }
    } catch (e) {
      print('Error auto-cleaning history: $e');
    }
  }

  // Lấy history theo level
  Future<List<HistoryRecord>> getHistoryByLevel(String levelId) async {
    final allHistory = await getHistory();
    return allHistory.where((record) => record.levelId == levelId).toList();
  }

  // Lấy history theo ngày (đã tự động xóa lịch sử cũ)
  Future<Map<String, List<HistoryRecord>>> getHistoryGroupedByDate() async {
    final allHistory = await getHistory(); // getHistory() đã tự động clean
    final Map<String, List<HistoryRecord>> grouped = {};
    
    for (var record in allHistory) {
      final dateKey = _getDateKey(record.completedAt);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(record);
    }
    
    return grouped;
  }

  // Xóa toàn bộ history
  Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (e) {
      print('Error clearing history: $e');
    }
  }

  // Xóa history cũ hơn X ngày
  Future<void> clearOldHistory(int days) async {
    try {
      final allHistory = await getHistory();
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      
      final filteredHistory = allHistory
          .where((record) => record.completedAt.isAfter(cutoffDate))
          .toList();
      
      final prefs = await SharedPreferences.getInstance();
      final jsonList = filteredHistory.map((r) => r.toJson()).toList();
      await prefs.setString(_historyKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error clearing old history: $e');
    }
  }

  // Helper: Get date key for grouping
  String _getDateKey(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Hôm nay';
    } else if (difference.inDays == 1) {
      return 'Hôm qua';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else if (difference.inDays < 30) {
      return 'Tuần này';
    } else {
      return '${date.month}/${date.year}';
    }
  }

  // Thống kê (đã tự động xóa lịch sử cũ)
  Future<Map<String, dynamic>> getStatistics() async {
    final allHistory = await getHistory(); // getHistory() đã tự động clean
    
    if (allHistory.isEmpty) {
      return {
        'totalAttempts': 0,
        'averageScore': 0,
        'perfectScores': 0,
        'totalQuestions': 0,
      };
    }
    
    int totalScore = 0;
    int perfectScores = 0;
    int totalQuestions = 0;
    
    for (var record in allHistory) {
      totalScore += record.score;
      totalQuestions += record.totalQuestions;
      if (record.percentage == 100) perfectScores++;
    }
    
    return {
      'totalAttempts': allHistory.length,
      'averageScore': (totalScore / totalQuestions * 100).round(),
      'perfectScores': perfectScores,
      'totalQuestions': totalQuestions,
    };
  }
}
