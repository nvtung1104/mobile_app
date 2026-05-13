import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/level_model.dart';
import '../models/question_model.dart';
import '../services/question_generator.dart';
import '../services/audio_service.dart';
import '../utils/emoji_helper.dart';
import '../widgets/lottie_emoji_widget.dart';
import '../widgets/animated_check_button.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final Level level;

  const QuizScreen({super.key, required this.level});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int score = 0;
  int currentQuestion = 0;
  late int totalQuestions;
  bool hintsOn = false;
  int? selectedAnswer;
  
  late List<Question> questions;
  late Question currentQ;
  late AudioService _audioService;
  late ConfettiController _confettiController;
  late String randomEmoji; // Random emoji cho mỗi câu hỏi
  
  bool _isProcessing = false; // ✅ FIX: Ngăn spam button

  @override
  void initState() {
    super.initState();
    _audioService = AudioService();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 800));
    totalQuestions = widget.level.numberOfQuestions;
    final generator = QuestionGenerator();
    
    // Use new method for 9 levels
    if (widget.level.id.startsWith('level_')) {
      questions = generator.generateQuestionsForLevel(widget.level);
    } else {
      questions = generator.generateQuestions(
        widget.level.questionType,
        totalQuestions,
      );
    }
    currentQ = questions[currentQuestion];
    
    // Random emoji cho câu hỏi đầu tiên
    randomEmoji = EmojiHelper.getRandomEmoji();
    
    // Speak the question
    _speakQuestion();
  }

  @override
  void dispose() {
    _audioService.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _speakQuestion() async {
    // Speak question in English
    String questionText = '';
    if (currentQ.type == QuestionType.addition) {
      questionText = '${_numberToWord(currentQ.num1)} plus ${_numberToWord(currentQ.num2)} is';
    } else if (currentQ.type == QuestionType.subtraction) {
      questionText = '${_numberToWord(currentQ.num1)} minus ${_numberToWord(currentQ.num2)} is';
    }
    await _audioService.speakText(questionText);
  }

  String _numberToWord(int number) {
    const words = [
      'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
      'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen'
    ];
    const tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
    
    if (number < 20) {
      return words[number];
    } else if (number < 100) {
      int ten = number ~/ 10;
      int unit = number % 10;
      return unit == 0 ? tens[ten] : '${tens[ten]} ${words[unit]}';
    } else {
      return number.toString();
    }
  }

  void checkAnswer() async {
    // ✅ FIX: Ngăn spam button
    if (_isProcessing) return;
    if (selectedAnswer == null) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    try {
      if (selectedAnswer == currentQ.correctAnswer) {
        // ✅ Không await TTS trước khi xử lý logic
        _confettiController.play();
        setState(() {
          score++;
        });
        
        // TTS chạy song song, không block
        _audioService.speakCorrect().catchError((_) {});
        
        await Future.delayed(const Duration(milliseconds: 800));
        
        if (currentQuestion < totalQuestions - 1) {
          setState(() {
            currentQuestion++;
            currentQ = questions[currentQuestion];
            selectedAnswer = null;
            randomEmoji = EmojiHelper.getRandomEmoji(); // Random emoji mới
            _isProcessing = false; // ✅ Unlock button
          });
          _speakQuestion();
        } else {
          _navigateToResult();
        }
      } else {
        _audioService.speakWrong().catchError((_) {});
        setState(() {
          _isProcessing = false; // ✅ Unlock button
        });
        _showWrongAnswerDialog();
      }
    } catch (e) {
      debugPrint('checkAnswer error: $e');
      // Vẫn chạy logic dù TTS lỗi
      if (selectedAnswer == currentQ.correctAnswer) {
        setState(() {
          score++;
        });
        if (currentQuestion < totalQuestions - 1) {
          setState(() {
            currentQuestion++;
            currentQ = questions[currentQuestion];
            selectedAnswer = null;
            randomEmoji = EmojiHelper.getRandomEmoji(); // Random emoji mới
            _isProcessing = false; // ✅ Unlock button
          });
          _speakQuestion();
        } else {
          _navigateToResult();
        }
      } else {
        setState(() {
          _isProcessing = false; // ✅ Unlock button
        });
        _showWrongAnswerDialog();
      }
    }
  }

  void _showWrongAnswerDialog() {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    final isSmallScreen = size.width < 400;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isLandscape ? size.width * 0.6 : size.width * 0.85,
            maxHeight: isLandscape ? size.height * 0.75 : size.height * 0.4,
          ),
          padding: EdgeInsets.all(isLandscape ? 20 : (isSmallScreen ? 20 : 30)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.red[50]!,
                Colors.orange[50]!,
              ],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: isLandscape ? 50 : (isSmallScreen ? 60 : 80),
                  height: isLandscape ? 50 : (isSmallScreen ? 60 : 80),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '😅',
                      style: TextStyle(fontSize: isLandscape ? 30 : (isSmallScreen ? 35 : 50)),
                    ),
                  ),
                ),
                SizedBox(height: isLandscape ? 10 : (isSmallScreen ? 15 : 20)),
                
                Text(
                  'Oops!',
                  style: TextStyle(
                    fontSize: isLandscape ? 24 : (isSmallScreen ? 26 : 32),
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                SizedBox(height: isLandscape ? 6 : (isSmallScreen ? 8 : 10)),
                
                Text(
                  'Try again!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isLandscape ? 14 : (isSmallScreen ? 16 : 18),
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: isLandscape ? 15 : (isSmallScreen ? 20 : 30)),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        selectedAnswer = null;
                        _isProcessing = false; // ✅ Unlock button
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: isLandscape ? 10 : (isSmallScreen ? 12 : 15),
                      ),
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange[400]!, Colors.red[400]!],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        constraints: BoxConstraints(
                          minHeight: isLandscape ? 35 : (isSmallScreen ? 40 : 50),
                        ),
                        child: Text(
                          'Try Again',
                          style: TextStyle(
                            fontSize: isLandscape ? 14 : (isSmallScreen ? 16 : 18),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _askExitConfirmation() async {
    final bool? shouldExit = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Confirm exit',
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE8F4FF), Color(0xFFFDECEA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('❗', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Bạn có muốn thoát?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF473F2D),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tiến độ bài đang làm sẽ không được lưu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey[400]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Ở lại',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Thoát',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              )),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
    );

    return shouldExit ?? false;
  }

  Future<bool> _onWillPop() async {
    return await _askExitConfirmation();
  }

  void _navigateToResult() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          score: score,
          totalQuestions: totalQuestions,
          levelTitle: widget.level.title,
          levelId: widget.level.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    final padding = isLandscape ? size.height * 0.03 : size.width * 0.04;
    final headerFontSize = isLandscape 
        ? (size.height * 0.035).clamp(14.0, 18.0)
        : (size.width * 0.04).clamp(16.0, 20.0);
    final iconSize = isLandscape 
        ? (size.height * 0.045).clamp(18.0, 24.0)
        : (size.width * 0.05).clamp(20.0, 28.0);
    
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                children: [
                  // Header - Row 3 phần: trái / giữa / phải
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Trái: back + score
                      Expanded(
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () async {
                                if (await _onWillPop()) {
                                  Navigator.pop(context);
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.all(padding * 0.8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(Icons.arrow_back, size: iconSize, color: Colors.grey[700]),
                              ),
                            ),
                            SizedBox(width: padding),
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: padding * 1.2,
                                  vertical: padding * 0.8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.yellow[100],
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, color: Colors.amber, size: iconSize),
                                    SizedBox(width: padding * 0.3),
                                    Text('$score',
                                        style: TextStyle(fontSize: headerFontSize, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Giữa: số câu hỏi
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: padding * 1.5,
                          vertical: padding * 0.8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          '${currentQuestion + 1} / $totalQuestions',
                          style: TextStyle(
                            fontSize: headerFontSize * 0.9,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      // Phải: hints icon (ẩn từ level 7+)
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // ✅ Chỉ hiện hints cho level 1-6
                            if (!widget.level.id.startsWith('level_') ||
                                int.tryParse(widget.level.id.replaceAll('level_', ''))! <= 6)
                              GestureDetector(
                                onTap: () => setState(() => hintsOn = !hintsOn),
                                child: Container(
                                  padding: EdgeInsets.all(padding * 0.8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: hintsOn
                                          ? [Colors.pink[300]!, Colors.orange[300]!]
                                          : [Colors.grey[400]!, Colors.grey[500]!],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.lightbulb, color: Colors.white, size: iconSize),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isLandscape ? padding * 0.8 : padding * 1.5),
                  
                  // Question Card
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(isLandscape ? padding : padding * 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(isLandscape ? 20 : 30),
                        border: Border.all(color: Colors.amber, width: 3),
                      ),
                      child: _buildQuestionContent(isLandscape, padding),
                    ),
                  ),
                  SizedBox(height: isLandscape ? padding * 0.8 : padding * 1.5),
                  
                  // Answer options
                  Wrap(
                    spacing: padding,
                    runSpacing: padding,
                    alignment: WrapAlignment.center,
                    children: currentQ.options.map((option) {
                      bool isSelected = selectedAnswer == option;
                      final buttonSize = isLandscape
                          ? (size.height * 0.12).clamp(50.0, 70.0)
                          : (size.width * 0.14).clamp(60.0, 80.0);
                      final buttonFontSize = isLandscape
                          ? (size.height * 0.08).clamp(20.0, 30.0)
                          : (size.width * 0.06).clamp(24.0, 36.0);
                      
                      return GestureDetector(
                        onTap: () async {
                          setState(() {
                            selectedAnswer = option;
                          });
                          await _audioService.speakNumber(option);
                        },
                        child: Container(
                          width: buttonSize,
                          height: buttonSize,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.blue : Colors.blue[50],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.blue,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$option',
                              style: TextStyle(
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : Colors.blue,
                              ),
                            ),
                          ),
                        )
                        // ✅ Bounce khi được chọn
                        .animate(target: isSelected ? 1 : 0)
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.15, 1.15),
                          duration: 150.ms,
                          curve: Curves.easeOut,
                        ),
                      )
                      // ✅ Stagger: mỗi button xuất hiện lần lượt
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1, 1),
                        duration: 300.ms,
                        delay: (currentQ.options.indexOf(option) * 60).ms,
                        curve: Curves.elasticOut,
                      );
                    }).toList(),
                  ),
                  SizedBox(height: isLandscape ? padding * 0.8 : padding * 1.5),
                  
                  // Check button với animation
                  AnimatedCheckButton(
                    onTap: checkAnswer,
                    fontSize: isLandscape
                        ? (size.height * 0.045).clamp(16.0, 22.0)
                        : (size.width * 0.05).clamp(20.0, 28.0),
                    verticalPadding: isLandscape ? padding * 0.8 : padding * 1.2,
                    borderRadius: isLandscape ? 20 : 30,
                  )
                  .animate()
                  .slideY(begin: 0.3, end: 0, duration: 400.ms, curve: Curves.easeOut)
                  .fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ),
          // Confetti widget
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.06,
              emissionFrequency: 0.15,
              numberOfParticles: 10,
              gravity: 0.4,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
            ),
          ),
        ],
      ),
    ),
  );
  }

  Widget _buildQuestionContent(bool isLandscape, double padding) {
    final size = MediaQuery.of(context).size;
    final emojiSize = isLandscape
        ? (size.height * 0.06).clamp(20.0, 30.0)
        : (size.width * 0.06).clamp(25.0, 35.0);
    final numberSize = isLandscape
        ? (size.height * 0.15).clamp(35.0, 50.0)
        : (size.width * 0.12).clamp(40.0, 60.0);
    final operatorSize = isLandscape
        ? (size.height * 0.12).clamp(30.0, 40.0)
        : (size.width * 0.1).clamp(35.0, 50.0);
    final questionMarkSize = isLandscape
        ? (size.height * 0.2).clamp(50.0, 70.0)
        : (size.width * 0.15).clamp(60.0, 90.0);

    return isLandscape
        ? Row(
            children: [
              if (hintsOn)
                Expanded(
                  flex: 2,
                  child: _buildHints(emojiSize, padding),
                ),
              Expanded(
                flex: hintsOn ? 3 : 1,
                child: _buildEquation(numberSize, operatorSize, questionMarkSize, padding),
              ),
            ],
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hintsOn) ...[
                Flexible(
                  child: _buildHints(emojiSize, padding),
                ),
                SizedBox(height: padding),
              ],
              _buildEquation(numberSize, operatorSize, questionMarkSize, padding),
            ],
          );
  }

  Widget _buildHints(double emojiSize, double padding) {
    // Adjust emoji size based on count to prevent overflow
    double adjustedEmojiSize = emojiSize;
    int maxCount = currentQ.num1 > currentQ.num2 ? currentQ.num1 : currentQ.num2;
    
    if (maxCount > 50) {
      adjustedEmojiSize = emojiSize * 0.35;
    } else if (maxCount > 30) {
      adjustedEmojiSize = emojiSize * 0.45;
    } else if (maxCount > 20) {
      adjustedEmojiSize = emojiSize * 0.55;
    } else if (maxCount > 15) {
      adjustedEmojiSize = emojiSize * 0.6;
    } else if (maxCount > 10) {
      adjustedEmojiSize = emojiSize * 0.75;
    } else if (maxCount > 6) {
      adjustedEmojiSize = emojiSize * 0.85;
    }
    
    double spacing = maxCount > 20 ? 2 : 3;
    
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Box num1
          Container(
            padding: EdgeInsets.all(padding * 0.6),
            decoration: BoxDecoration(
              color: Colors.yellow[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.yellow[200]!, width: 2),
            ),
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children: List.generate(
                currentQ.num1,
                (index) => LottieEmojiWidget(
                  lottiePath: randomEmoji,
                  size: adjustedEmojiSize,
                ),
              ),
            ),
          ),
          SizedBox(height: padding * 0.3),
          // ✅ Operator
          Text(
            currentQ.type == QuestionType.addition ? '+' : '-',
            style: TextStyle(
              fontSize: adjustedEmojiSize * 1.2,
              color: currentQ.type == QuestionType.addition ? Colors.pink : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: padding * 0.3),
          // ✅ Box num2
          Container(
            padding: EdgeInsets.all(padding * 0.6),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!, width: 2),
            ),
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children: List.generate(
                currentQ.num2,
                (index) => LottieEmojiWidget(
                  lottiePath: randomEmoji,
                  size: adjustedEmojiSize,
                ),
              ),
            ),
          ),
          SizedBox(height: padding * 0.3),
          // ✅ Dấu = và answer box
          Text(
            '=',
            style: TextStyle(
              fontSize: adjustedEmojiSize * 1.2,
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: padding * 0.3),
          // ✅ Answer box — hiển thị kết quả để trẻ đếm
          Container(
            padding: EdgeInsets.all(padding * 0.6),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!, width: 2),
            ),
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children: List.generate(
                (currentQ.type == QuestionType.addition
                    ? currentQ.num1 + currentQ.num2
                    : currentQ.num1 - currentQ.num2).abs(),
                (index) => LottieEmojiWidget(
                  lottiePath: randomEmoji,
                  size: adjustedEmojiSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquation(double numberSize, double operatorSize, double questionMarkSize, double padding) {
    final hiddenPos = currentQ.hiddenPosition ?? 2; // Default: answer position
    
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // First number
            _buildNumberOrQuestion(
              value: currentQ.num1,
              isHidden: hiddenPos == 0,
              numberSize: numberSize,
              questionMarkSize: questionMarkSize,
              color: Colors.blue,
            ),
            SizedBox(width: padding * 0.8),
            
            // Operator
            Text(
              currentQ.operatorSymbol,
              style: TextStyle(
                fontSize: operatorSize,
                fontWeight: FontWeight.bold,
                color: Colors.pink,
              ),
            ),
            SizedBox(width: padding * 0.8),
            
            // Second number
            _buildNumberOrQuestion(
              value: currentQ.num2,
              isHidden: hiddenPos == 1,
              numberSize: numberSize,
              questionMarkSize: questionMarkSize,
              color: Colors.green,
            ),
            SizedBox(width: padding * 0.8),
            
            // Equals sign
            Text(
              '=',
              style: TextStyle(
                fontSize: operatorSize,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(width: padding * 0.8),
            
            // Answer
            _buildNumberOrQuestion(
              value: currentQ.num1 + (currentQ.type == QuestionType.addition ? currentQ.num2 : -currentQ.num2),
              isHidden: hiddenPos == 2,
              numberSize: numberSize,
              questionMarkSize: questionMarkSize,
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberOrQuestion({
    required int value,
    required bool isHidden,
    required double numberSize,
    required double questionMarkSize,
    required Color color,
  }) {
    if (!isHidden) {
      return Text(
        '$value',
        style: TextStyle(
          fontSize: numberSize,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );
    }
    
    // Hidden number - show question mark box
    // ✅ Tính toán kích thước dựa trên số chữ số
    String displayText = selectedAnswer?.toString() ?? '?';
    int digitCount = displayText == '?' ? 1 : displayText.length;
    
    // Tăng width cho số 3 chữ số
    double boxWidth = questionMarkSize;
    double fontSize = numberSize * 0.9;
    
    if (digitCount >= 3) {
      boxWidth = questionMarkSize * 1.4; // Tăng 40% cho số 3 chữ số
      fontSize = numberSize * 0.75; // Giảm font size một chút
    } else if (digitCount == 2) {
      boxWidth = questionMarkSize * 1.1; // Tăng 10% cho số 2 chữ số
    }
    
    return CustomPaint(
      painter: DashedBorderPainter(
        color: Colors.blue[300]!,
        strokeWidth: 3,
        dashWidth: 8,
        dashSpace: 4,
      ),
      child: Container(
        width: boxWidth,
        height: questionMarkSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.blue[50],
        ),
        child: Center(
          child: Text(
            displayText,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: selectedAnswer != null ? Colors.blue : Colors.blue[300],
            ),
          ),
        ),
      ),
    );
  }
}


class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(12),
      ));

    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final dashPath = Path();
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      bool draw = true;

      while (distance < metric.length) {
        final length = draw ? dashWidth : dashSpace;
        final end = distance + length;

        if (end > metric.length) {
          if (draw) {
            dashPath.addPath(
              metric.extractPath(distance, metric.length),
              Offset.zero,
            );
          }
          break;
        }

        if (draw) {
          dashPath.addPath(
            metric.extractPath(distance, end),
            Offset.zero,
          );
        }

        distance = end;
        draw = !draw;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace;
  }
}
