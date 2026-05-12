import 'package:flutter/foundation.dart';
import '../models/question_model.dart';
import '../models/level_model.dart';
import '../services/question_generator.dart';

class QuizProvider extends ChangeNotifier {
  final QuestionGenerator _generator = QuestionGenerator();
  
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _hintsEnabled = true;
  
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get score => _score;
  bool get hintsEnabled => _hintsEnabled;
  
  Question? get currentQuestion {
    if (_questions.isEmpty || _currentQuestionIndex >= _questions.length) {
      return null;
    }
    return _questions[_currentQuestionIndex];
  }
  
  void initializeQuiz(Level level) {
    _questions = _generator.generateQuestions(
      level.questionType,
      level.numberOfQuestions,
    );
    _currentQuestionIndex = 0;
    _score = 0;
    notifyListeners();
  }
  
  void toggleHints() {
    _hintsEnabled = !_hintsEnabled;
    notifyListeners();
  }
  
  bool checkAnswer(int answer) {
    if (currentQuestion == null) return false;
    
    bool isCorrect = answer == currentQuestion!.correctAnswer;
    if (isCorrect) {
      _score++;
    }
    notifyListeners();
    return isCorrect;
  }
  
  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }
  
  bool get isQuizComplete => _currentQuestionIndex >= _questions.length - 1;
  
  void reset() {
    _questions = [];
    _currentQuestionIndex = 0;
    _score = 0;
    _hintsEnabled = true;
    notifyListeners();
  }
}
