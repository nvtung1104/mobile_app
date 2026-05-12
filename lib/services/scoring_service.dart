class ScoringService {
  int calculateScore(int correctAnswers, int totalQuestions) {
    return correctAnswers;
  }
  
  double calculatePercentage(int correctAnswers, int totalQuestions) {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions) * 100;
  }
  
  String getPerformanceLevel(double percentage) {
    if (percentage >= 90) return 'Excellent';
    if (percentage >= 70) return 'Good';
    if (percentage >= 50) return 'Fair';
    return 'Keep Trying';
  }
}
