enum QuestionType {
  addition,      // Phép cộng - A+B=?
  subtraction,   // Phép trừ - A-B=?
  mixed,         // Cộng VÀ trừ ngẫu nhiên
  multiplication,// Phép nhân - A×B=?
  division,      // Phép chia - A÷B=?
  missingNumber, // Tìm số thiếu - 4, 5, ?, 7
  numberSequence,// Dãy số - 1, 2, 3, ?
  comparing,     // So sánh - 5 > ?
  matching,      // Ghép cặp emoji với số
  counting,      // Đếm số lượng vật
  decompose,     // Tách số - 42 = 23 + ?
}

class Question {
  final int num1;
  final int num2;
  final QuestionType type;
  final int correctAnswer;
  final List<int> options;
  final List<int>? sequence; // For missing number questions
  final int? missingIndex;   // Position of missing number
  final String? emoji;       // For counting questions
  final List<MatchingPair>? matchingPairs; // For matching questions
  final int? hiddenPosition; // For hidden number: 0=num1, 1=num2, 2=answer

  Question({
    required this.num1,
    required this.num2,
    required this.type,
    required this.correctAnswer,
    required this.options,
    this.sequence,
    this.missingIndex,
    this.emoji,
    this.matchingPairs,
    this.hiddenPosition,
  });

  String get operatorSymbol {
    switch (type) {
      case QuestionType.addition:
        return '+';
      case QuestionType.subtraction:
        return '-';
      case QuestionType.mixed:
        return '+'; // mixed sẽ được resolve thành addition hoặc subtraction
      case QuestionType.multiplication:
        return '×';
      case QuestionType.division:
        return '÷';
      default:
        return '';
    }
  }
  
  bool get isMissingNumber => type == QuestionType.missingNumber;
  bool get isNumberSequence => type == QuestionType.numberSequence;
  bool get isCounting => type == QuestionType.counting;
  bool get isMatching => type == QuestionType.matching;
}

class MatchingPair {
  final String emoji;
  final int count;
  final int number;

  MatchingPair({
    required this.emoji,
    required this.count,
    required this.number,
  });
}
