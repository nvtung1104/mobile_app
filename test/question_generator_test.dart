import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/models/question_model.dart';
import 'package:myapp/services/question_generator.dart';

void main() {
  group('QuestionGenerator', () {
    test('Generates addition questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.addition, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.addition);
        expect(q.correctAnswer, q.num1 + q.num2);
      }
    });

    test('Generates subtraction questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.subtraction, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.subtraction);
        expect(q.correctAnswer, q.num1 - q.num2);
        expect(q.correctAnswer, greaterThanOrEqualTo(0));
      }
    });

    test('Generates multiplication questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.multiplication, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.multiplication);
        expect(q.correctAnswer, q.num1 * q.num2);
      }
    });

    test('Generates division questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.division, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.division);
        expect(q.num1, q.num2 * q.correctAnswer);
      }
    });

    test('Generates counting questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.counting, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.counting);
        expect(q.emoji, isNotNull);
        expect(q.correctAnswer, greaterThanOrEqualTo(1));
        expect(q.correctAnswer, lessThanOrEqualTo(10));
      }
    });

    test('Generates missing number questions', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.missingNumber, 5);
      
      expect(questions.length, 5);
      for (var q in questions) {
        expect(q.type, QuestionType.missingNumber);
        expect(q.sequence, isNotNull);
        expect(q.sequence!.length, 4);
        expect(q.missingIndex, isNotNull);
      }
    });

    test('All questions have correct answer in options', () {
      final generator = QuestionGenerator();
      final questions = generator.generateQuestions(QuestionType.addition, 10);
      
      for (var q in questions) {
        expect(q.options.contains(q.correctAnswer), isTrue);
      }
    });
  });
}
