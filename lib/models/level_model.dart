import 'question_model.dart';

class Level {
  final String id;
  final String title;
  final String icon;
  final QuestionType questionType;
  final bool isLocked;
  final int numberOfQuestions;
  final int minNumber;
  final int maxNumber;
  final bool includeHiddenNumber; // Tìm ẩn số
  final bool? withCarry; // null = không quan tâm, false = no carry, true = with carry

  Level({
    required this.id,
    required this.title,
    required this.icon,
    required this.questionType,
    this.isLocked = false,
    this.numberOfQuestions = 20,
    this.minNumber = 1,
    this.maxNumber = 10,
    this.includeHiddenNumber = false,
    this.withCarry,  // null by default
  });
}
