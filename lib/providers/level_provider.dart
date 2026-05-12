import 'package:flutter/foundation.dart';
import '../models/level_model.dart';
import '../models/question_model.dart';
import '../models/topic_tab.dart';

class LevelProvider extends ChangeNotifier {
  final Map<String, int> _levelProgress = {};
  
  final Map<TopicTab, List<Level>> _levelsByTab = {
    TopicTab.quantity: [
      Level(
        id: 'number_sequence',
        title: 'NUMBER SEQUENCE',
        icon: '🐱',
        questionType: QuestionType.addition,
      ),
      Level(
        id: 'missing_number',
        title: 'MISSING NUMBER',
        icon: '🐱',
        questionType: QuestionType.addition,
      ),
      Level(
        id: 'matching',
        title: 'MATCHING',
        icon: '🐱',
        questionType: QuestionType.addition,
      ),
      Level(
        id: 'comparing',
        title: 'COMPARING',
        icon: '🐱',
        questionType: QuestionType.addition,
      ),
    ],
    TopicTab.nineLevels: [
      Level(
        id: 'addition',
        title: 'ADDITION',
        icon: '➕',
        questionType: QuestionType.addition,
      ),
      Level(
        id: 'subtraction',
        title: 'SUBTRACTION',
        icon: '➖',
        questionType: QuestionType.subtraction,
      ),
      Level(
        id: 'multiplication',
        title: 'MULTIPLICATION',
        icon: '✖️',
        questionType: QuestionType.multiplication,
      ),
      Level(
        id: 'division',
        title: 'DIVISION',
        icon: '➗',
        questionType: QuestionType.division,
      ),
    ],
    TopicTab.decompose: [],
    TopicTab.compose: [],
  };
  
  Map<TopicTab, List<Level>> get levelsByTab => _levelsByTab;
  
  int getLevelProgress(String levelId) {
    return _levelProgress[levelId] ?? 0;
  }
  
  void updateLevelProgress(String levelId, int score) {
    _levelProgress[levelId] = score;
    notifyListeners();
  }
  
  bool isLevelUnlocked(String levelId) {
    // Logic to determine if level is unlocked
    return true; // For now, all levels are unlocked
  }
}
