import 'dart:math';
import '../models/question_model.dart';
import '../models/level_model.dart';
import '../utils/emoji_helper.dart';

class QuestionGenerator {
  final Random _random = Random();

  List<Question> generateQuestions(QuestionType type, int count) {
    List<Question> questions = [];
    for (int i = 0; i < count; i++) {
      questions.add(_generateQuestion(type));
    }
    return questions;
  }

  List<Question> generateQuestionsForLevel(Level level) {
    List<Question> questions = [];
    for (int i = 0; i < level.numberOfQuestions; i++) {
      questions.add(_generateQuestionForLevel(level));
    }
    return questions;
  }

  Question _generateQuestionForLevel(Level level) {
    int num1, num2, answer;
    QuestionType type;
    int? hiddenPosition;
    
    // ✅ mixed = random cộng hoặc trừ, addition = chỉ cộng, subtraction = chỉ trừ
    bool isAddition;
    if (level.questionType == QuestionType.mixed) {
      isAddition = _random.nextBool();
    } else {
      isAddition = level.questionType == QuestionType.addition;
    }
    type = isAddition ? QuestionType.addition : QuestionType.subtraction;
    
    if (isAddition) {
      // Addition
      num1 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
      num2 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
      
      // withCarry == false: đảm bảo không nhớ (units digit sum < 10)
      if (level.withCarry == false && level.minNumber >= 20) {
        int attempts = 0;
        while ((num1 % 10) + (num2 % 10) >= 10 && attempts < 50) {
          num2 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
          attempts++;
        }
        // Nếu vẫn carry, force num2 units digit
        if ((num1 % 10) + (num2 % 10) >= 10) {
          num2 = (num2 ~/ 10) * 10 + _random.nextInt(10 - (num1 % 10));
        }
      }
      
      // withCarry == true: đảm bảo có nhớ (units digit sum >= 10)
      if (level.withCarry == true && level.minNumber >= 20) {
        int attempts = 0;
        while ((num1 % 10) + (num2 % 10) < 10 && attempts < 50) {
          num2 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
          attempts++;
        }
        // Nếu vẫn không carry, force
        if ((num1 % 10) + (num2 % 10) < 10) {
          int needed = 10 - (num1 % 10) + _random.nextInt(9);
          num2 = (num2 ~/ 10) * 10 + needed.clamp(0, 9);
        }
      }
      
      answer = num1 + num2;
    } else {
      // Subtraction
      num1 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
      num2 = _random.nextInt(level.maxNumber - level.minNumber + 1) + level.minNumber;
      if (num2 > num1) {
        int temp = num1; num1 = num2; num2 = temp;
      }
      if (num1 == num2) num1 = num2 + 1; // tránh 0
      
      // withCarry == false: đảm bảo không mượn (units digit num1 >= units digit num2)
      if (level.withCarry == false && level.minNumber >= 20) {
        int attempts = 0;
        while ((num1 % 10) < (num2 % 10) && attempts < 50) {
          num2 = _random.nextInt(num1 - level.minNumber + 1) + level.minNumber;
          attempts++;
        }
      }
      
      // withCarry == true: đảm bảo có mượn (units digit num1 < units digit num2)
      if (level.withCarry == true && level.minNumber >= 20) {
        int attempts = 0;
        while ((num1 % 10) >= (num2 % 10) && attempts < 50) {
          num2 = _random.nextInt(num1 - level.minNumber + 1) + level.minNumber;
          attempts++;
        }
      }
      
      answer = num1 - num2;
    }
    
    // ✅ Chọn vị trí ẩn số
    if (level.includeHiddenNumber) {
      // Random ẩn num1, num2, hoặc answer
      hiddenPosition = _random.nextInt(3);
    }
    // Nếu không includeHiddenNumber → hiddenPosition = null → answer hidden (mặc định trong equation)
    
    final correctAnswer = hiddenPosition == 0 ? num1
        : hiddenPosition == 1 ? num2
        : answer;
    
    List<int> options = _generateOptionsInRange(
      correctAnswer,
      level.minNumber,
      level.maxNumber,
    );
    
    return Question(
      num1: num1,
      num2: num2,
      type: type,
      correctAnswer: correctAnswer,
      options: options,
      hiddenPosition: hiddenPosition,
    );
  }

  Question _generateQuestion(QuestionType type) {
    switch (type) {
      case QuestionType.missingNumber:
        return _generateMissingNumberQuestion();
      case QuestionType.numberSequence:
        return _generateNumberSequenceQuestion();
      case QuestionType.counting:
        return _generateCountingQuestion();
      case QuestionType.matching:
        return _generateMatchingQuestion();
      case QuestionType.comparing:
        return _generateComparingQuestion();
      default:
        return _generateMathQuestion(type);
    }
  }

  Question _generateMathQuestion(QuestionType type) {
    int num1, num2, answer;

    switch (type) {
      case QuestionType.addition:
        num1 = _random.nextInt(9) + 1;
        num2 = _random.nextInt(9) + 1;
        answer = num1 + num2;
        break;
      case QuestionType.subtraction:
        num1 = _random.nextInt(10) + 5;
        num2 = _random.nextInt(num1);
        answer = num1 - num2;
        break;
      case QuestionType.multiplication:
        num1 = _random.nextInt(9) + 1;
        num2 = _random.nextInt(9) + 1;
        answer = num1 * num2;
        break;
      case QuestionType.division:
        num2 = _random.nextInt(9) + 1;
        answer = _random.nextInt(9) + 1;
        num1 = num2 * answer;
        break;
      default:
        num1 = 1;
        num2 = 1;
        answer = 2;
    }

    List<int> options = _generateOptions(answer, type);
    
    return Question(
      num1: num1,
      num2: num2,
      type: type,
      correctAnswer: answer,
      options: options,
    );
  }

  Question _generateMissingNumberQuestion() {
    // Generate a sequence of 4 consecutive numbers
    int startNum = _random.nextInt(7) + 1; // 1-7
    List<int> sequence = [
      startNum,
      startNum + 1,
      startNum + 2,
      startNum + 3,
    ];
    
    // Randomly choose which position will be missing (not first or last)
    int missingIndex = _random.nextInt(2) + 1; // 1 or 2
    int correctAnswer = sequence[missingIndex];
    
    // Generate options
    Set<int> optionsSet = {correctAnswer};
    while (optionsSet.length < 6) {
      int option = _random.nextInt(12) + 1;
      if (option > 0 && option <= 12) {
        optionsSet.add(option);
      }
    }
    
    List<int> options = optionsSet.toList();
    options.shuffle();
    
    return Question(
      num1: 0,
      num2: 0,
      type: QuestionType.missingNumber,
      correctAnswer: correctAnswer,
      options: options,
      sequence: sequence,
      missingIndex: missingIndex,
    );
  }

  Question _generateNumberSequenceQuestion() {
    // Generate a sequence where user needs to find the next number
    int startNum = _random.nextInt(8) + 1;
    List<int> sequence = [
      startNum,
      startNum + 1,
      startNum + 2,
    ];
    
    int correctAnswer = startNum + 3;
    
    Set<int> optionsSet = {correctAnswer};
    while (optionsSet.length < 6) {
      int option = _random.nextInt(12) + 1;
      if (option > 0 && option <= 12) {
        optionsSet.add(option);
      }
    }
    
    List<int> options = optionsSet.toList();
    options.shuffle();
    
    return Question(
      num1: 0,
      num2: 0,
      type: QuestionType.numberSequence,
      correctAnswer: correctAnswer,
      options: options,
      sequence: sequence,
      missingIndex: 3,
    );
  }

  Question _generateCountingQuestion() {
    // Generate a counting question with emojis
    int count = _random.nextInt(10) + 1; // 1-10
    
    // Get random emoji
    String selectedEmoji = EmojiHelper.getRandomEmoji();
    
    // Generate options
    Set<int> optionsSet = {count};
    while (optionsSet.length < 6) {
      int option = _random.nextInt(12) + 1;
      if (option > 0 && option <= 12) {
        optionsSet.add(option);
      }
    }
    
    List<int> options = optionsSet.toList();
    options.shuffle();
    
    return Question(
      num1: count,
      num2: 0,
      type: QuestionType.counting,
      correctAnswer: count,
      options: options,
      emoji: selectedEmoji,
    );
  }

  Question _generateMatchingQuestion() {
    // Generate 3 matching pairs with emojis
    List<String> emojiList = [
      'assets/lottie/grapes.json',
      'assets/lottie/octopus.json',
      'assets/lottie/butterfly.json',
      'assets/lottie/apple.json',
      'assets/lottie/strawberry.json',
      'assets/lottie/fish.json',
    ];
    emojiList.shuffle();
    
    List<MatchingPair> pairs = [];
    Set<int> usedNumbers = {};
    
    for (int i = 0; i < 3; i++) {
      int count;
      do {
        count = _random.nextInt(9) + 1; // 1-9
      } while (usedNumbers.contains(count));
      usedNumbers.add(count);
      
      pairs.add(MatchingPair(
        emoji: emojiList[i],
        count: count,
        number: count,
      ));
    }
    
    return Question(
      num1: 0,
      num2: 0,
      type: QuestionType.matching,
      correctAnswer: 0,
      options: [],
      matchingPairs: pairs,
    );
  }

  List<int> _generateOptions(int correctAnswer, QuestionType type) {
    Set<int> options = {correctAnswer};
    int maxValue = type == QuestionType.multiplication ? 81 : 18;
    
    while (options.length < 5) {
      int option = _random.nextInt(maxValue) + 1;
      if (option > 0) {
        options.add(option);
      }
    }
    
    List<int> optionsList = options.toList();
    optionsList.shuffle();
    return optionsList;
  }

  List<int> _generateOptionsInRange(int correctAnswer, int minValue, int maxValue) {
    Set<int> options = {correctAnswer};
    int range = maxValue - minValue + 1;
    
    while (options.length < 6) {
      int option = _random.nextInt(range * 2) + minValue;
      if (option > 0 && option <= maxValue * 2) {
        options.add(option);
      }
    }
    
    List<int> optionsList = options.toList();
    optionsList.shuffle();
    return optionsList;
  }

  Question _generateComparingQuestion() {
    // Generate two numbers to compare
    int num1 = _random.nextInt(10) + 1; // 1-10
    int num2 = _random.nextInt(10) + 1; // 1-10
    
    // ✅ FIX: Cho phép 2 số bằng nhau (dấu =)
    // Không cần while loop nữa
    
    // Determine the correct answer based on comparison
    // Use num1 for '<', -1 for '=', num2 for '>'
    int correctAnswer;
    if (num1 < num2) {
      correctAnswer = num1;  // '<' operator
    } else if (num1 > num2) {
      correctAnswer = num2;  // '>' operator
    } else {
      correctAnswer = -1;    // '=' operator
    }
    
    // Options are not needed for comparing (we use 3 fixed operators)
    List<int> options = [];
    
    // Random emoji for each question
    final randomEmoji = EmojiHelper.getRandomAnimalEmoji();
    
    return Question(
      num1: num1,
      num2: num2,
      type: QuestionType.comparing,
      correctAnswer: correctAnswer,
      options: options,
      emoji: randomEmoji,
    );
  }
}
