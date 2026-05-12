class SessionResult {
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final String levelId;

  SessionResult({
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.levelId,
  });

  double get percentage => (score / totalQuestions) * 100;
}
