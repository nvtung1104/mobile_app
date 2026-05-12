import 'package:flutter/foundation.dart';
import '../models/session_result.dart';

class ProgressProvider extends ChangeNotifier {
  final List<SessionResult> _history = [];
  
  List<SessionResult> get history => _history;
  
  void addResult(SessionResult result) {
    _history.add(result);
    notifyListeners();
  }
  
  int getTotalScore() {
    return _history.fold(0, (sum, result) => sum + result.score);
  }
  
  int getTotalQuestions() {
    return _history.fold(0, (sum, result) => sum + result.totalQuestions);
  }
  
  double getAveragePercentage() {
    if (_history.isEmpty) return 0;
    double totalPercentage = _history.fold(
      0,
      (sum, result) => sum + result.percentage,
    );
    return totalPercentage / _history.length;
  }
  
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
