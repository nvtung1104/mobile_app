class HistoryRecord {
  final String levelId;
  final String levelTitle;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final int percentage;

  HistoryRecord({
    required this.levelId,
    required this.levelTitle,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  }) : percentage = ((score / totalQuestions) * 100).round();

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'levelId': levelId,
      'levelTitle': levelTitle,
      'score': score,
      'totalQuestions': totalQuestions,
      'completedAt': completedAt.toIso8601String(),
      'percentage': percentage,
    };
  }

  // Create from JSON
  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    return HistoryRecord(
      levelId: json['levelId'] as String,
      levelTitle: json['levelTitle'] as String,
      score: json['score'] as int,
      totalQuestions: json['totalQuestions'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }

  // Format date for display
  String get formattedDate {
    final now = DateTime.now();
    
    // ✅ FIX: So sánh ngày thực tế (không dùng difference.inDays)
    final completedDate = DateTime(completedAt.year, completedAt.month, completedAt.day);
    final todayDate = DateTime(now.year, now.month, now.day);
    final daysDifference = todayDate.difference(completedDate).inDays;

    if (daysDifference == 0) {
      // Cùng ngày
      return 'Hôm nay ${completedAt.hour}:${completedAt.minute.toString().padLeft(2, '0')}';
    } else if (daysDifference == 1) {
      // Hôm qua
      return 'Hôm qua ${completedAt.hour}:${completedAt.minute.toString().padLeft(2, '0')}';
    } else if (daysDifference < 7) {
      // 2-6 ngày trước
      return '$daysDifference ngày trước';
    } else {
      // Hơn 7 ngày
      return '${completedAt.day}/${completedAt.month}/${completedAt.year}';
    }
  }

  // Get emoji based on score
  String get emoji {
    if (percentage == 100) return '🏆';
    if (percentage >= 80) return '⭐';
    if (percentage >= 60) return '👍';
    return '💪';
  }

  // Get color based on score
  String get colorName {
    if (percentage == 100) return 'gold';
    if (percentage >= 80) return 'green';
    if (percentage >= 60) return 'blue';
    return 'orange';
  }
}
