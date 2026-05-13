import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../models/level_model.dart';
import '../models/question_model.dart';
import '../services/question_generator.dart';
import '../services/audio_service.dart';
import '../utils/screen_utils.dart';
import '../widgets/lottie_emoji_widget.dart';
import '../widgets/animated_check_button.dart';
import 'result_screen.dart';

class QuantityQuizScreen extends StatefulWidget {
  final Level level;

  const QuantityQuizScreen({super.key, required this.level});

  @override
  State<QuantityQuizScreen> createState() => _QuantityQuizScreenState();
}

class _QuantityQuizScreenState extends State<QuantityQuizScreen> {
  int score = 0;
  int currentQuestion = 0;
  late int totalQuestions;
  int? selectedAnswer;

  late List<Question> questions;
  late Question currentQ;
  late AudioService _audioService;
  late ConfettiController _confettiController;

  // For matching
  String? selectedEmoji;
  int? selectedNumber;
  Map<String, int> matches = {};
  final List<Color> pairColors = [Colors.red, Colors.blue, Colors.green];
  List<MatchingPair> shuffledNumbers = [];

  // ✅ FIX: GlobalKeys để đo tọa độ thực của từng box
  List<GlobalKey> emojiKeys = [];
  List<GlobalKey> numberKeys = [];
  // ✅ Key của CustomPaint để làm gốc tọa độ chính xác
  final GlobalKey _painterKey = GlobalKey();
  final GlobalKey _customPaintKey = GlobalKey();
  
  bool _isProcessing = false; // ✅ FIX: Ngăn spam button

  @override
  void initState() {
    super.initState();
    _audioService = AudioService();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 800));
    totalQuestions = widget.level.numberOfQuestions;
    final generator = QuestionGenerator();

    questions = generator.generateQuestions(
      widget.level.questionType,
      totalQuestions,
    );
    currentQ = questions[currentQuestion];
    _shuffleNumbersForMatching();
    _initMatchingKeys(); // ✅ FIX
    _speakQuestion();
  }

  // ✅ FIX: Khởi tạo GlobalKey cho mỗi pair
  void _initMatchingKeys() {
    final count = currentQ.matchingPairs?.length ?? 0;
    emojiKeys = List.generate(count, (_) => GlobalKey());
    numberKeys = List.generate(count, (_) => GlobalKey());
  }

  void _shuffleNumbersForMatching() {
    if (currentQ.type == QuestionType.matching &&
        currentQ.matchingPairs != null) {
      shuffledNumbers = List.from(currentQ.matchingPairs!);
      shuffledNumbers.shuffle();
    }
  }

  @override
  void dispose() {
    _audioService.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _speakQuestion() async {
    switch (currentQ.type) {
      case QuestionType.counting:
        await _audioService.speakText('Count the items');
        break;
      case QuestionType.missingNumber:
        await _audioService.speakText('Find the missing number');
        break;
      case QuestionType.matching:
        await _audioService.speakText('Match the emojis with numbers');
        break;
      case QuestionType.comparing:
        await _audioService.speakText('Which number is greater?');
        break;
      default:
        break;
    }
  }

  void checkAnswer() async {
    // ✅ FIX: Ngăn spam button
    if (_isProcessing) return;
    
    if (currentQ.type == QuestionType.matching) {
      _checkMatching();
      return;
    }
    if (selectedAnswer == null) return;
    
    setState(() {
      _isProcessing = true;
    });

    try {
      if (selectedAnswer == currentQ.correctAnswer) {
        // ✅ Không await TTS trước khi xử lý logic
        _confettiController.play();
        setState(() => score++);
        
        // TTS chạy song song, không block
        _audioService.speakCorrect().catchError((_) {});
        
        await Future.delayed(const Duration(milliseconds: 800));
        _nextQuestion();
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
        setState(() => score++);
        _nextQuestion();
      } else {
        setState(() {
          _isProcessing = false; // ✅ Unlock button
        });
        _showWrongAnswerDialog();
      }
    }
  }

  void _nextQuestion() {
    if (currentQuestion < totalQuestions - 1) {
      setState(() {
        currentQuestion++;
        currentQ = questions[currentQuestion];
        selectedAnswer = null;
        matches.clear();
        selectedEmoji = null;
        selectedNumber = null;
        _shuffleNumbersForMatching();
        _initMatchingKeys(); // ✅ FIX: reset keys cho câu mới
        _isProcessing = false; // ✅ Unlock button
      });
      _speakQuestion();
    } else {
      _navigateToResult();
    }
  }

  void _handleEmojiTap(String emoji) {
    if (matches.containsKey(emoji)) return;
    setState(() {
      selectedEmoji = emoji;
      if (selectedNumber != null) {
        matches[selectedEmoji!] = selectedNumber!;
        selectedEmoji = null;
        selectedNumber = null;
      }
    });
  }

  void _handleNumberTap(int number) {
    if (matches.containsValue(number)) return;
    setState(() {
      selectedNumber = number;
      if (selectedEmoji != null) {
        matches[selectedEmoji!] = selectedNumber!;
        selectedEmoji = null;
        selectedNumber = null;
      }
    });
  }

  void _checkMatching() async {
    // ✅ FIX: Ngăn spam button
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    debugPrint('🔍 _checkMatching called');
    debugPrint('Matches: $matches');
    debugPrint('Required pairs: ${currentQ.matchingPairs?.length}');
    
    try {
      // Kiểm tra đã nối đủ chưa
      if (matches.length != currentQ.matchingPairs!.length) {
        debugPrint('⚠️ Not all pairs matched');
        _audioService.speakText('Please match all pairs').catchError((_) {});
        setState(() {
          _isProcessing = false; // ✅ Unlock button
        });
        return;
      }

      // Kiểm tra từng cặp có đúng không
      bool allCorrect = true;
      for (var entry in matches.entries) {
        final pair =
            currentQ.matchingPairs!.firstWhere((p) => p.emoji == entry.key);
        debugPrint('Checking: ${entry.key} -> ${entry.value} (expected: ${pair.number})');
        // ✅ FIX: So sánh pair.number (không phải pair.count)
        if (pair.number != entry.value) {
          allCorrect = false;
          debugPrint('❌ Wrong match!');
          break;
        }
      }

      if (allCorrect) {
        debugPrint('✅ All correct!');
        // ✅ TTS chạy song song, không block
        _confettiController.play();
        setState(() => score++);
        _audioService.speakCorrect().catchError((_) {});
        
        await Future.delayed(const Duration(milliseconds: 1500));
        _nextQuestion();
      } else {
        debugPrint('❌ Some matches are wrong');
        _audioService.speakWrong().catchError((_) {});
        setState(() {
          _isProcessing = false; // ✅ Unlock button
        });
        _showWrongAnswerDialog();
      }
    } catch (e) {
      debugPrint('❌ _checkMatching error: $e');
      // Fallback: nếu lỗi thì coi như sai
      setState(() {
        _isProcessing = false; // ✅ Unlock button
      });
      _showWrongAnswerDialog();
    }
  }

  void _resetMatches() {
    setState(() {
      matches.clear();
      selectedEmoji = null;
      selectedNumber = null;
    });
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
                  colors: [Color(0xFFFFF5E5), Color(0xFFFFE4E1)],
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
                      color: Colors.orange[100],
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

  void _showWrongAnswerDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                    color: Colors.red[100], shape: BoxShape.circle),
                child: const Center(
                    child: Text('😅', style: TextStyle(fontSize: 50))),
              ),
              const SizedBox(height: 20),
              Text('Oops!',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700])),
              const SizedBox(height: 10),
              Text('Try again!',
                  style: TextStyle(fontSize: 18, color: Colors.grey[700])),
              const SizedBox(height: 30),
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
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.orange[400],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Try Again',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    final screen = context.screen;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(screen.padding),
              child: Column(
                children: [
                  _buildHeader(screen),
                  SizedBox(height: screen.padding * 1.5),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(screen.padding * 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.amber, width: 3),
                      ),
                      child: _buildQuestionContent(screen),
                    ),
                  ),
                  SizedBox(height: screen.padding * 1.5),
                  
                  // Answer options hoặc Reset button cho matching
                  if (currentQ.type == QuestionType.matching)
                    _buildResetButton(screen)
                  else if (currentQ.type == QuestionType.comparing)
                    _buildComparingOptions(screen)
                  else
                    _buildAnswerOptions(screen),
                  SizedBox(height: screen.padding * 1.5),
                  
                  // Check button
                  _buildCheckButton(screen),
                ],
              ),
            ),
          ),
          _buildConfetti(),
        ],
      ),
    ),
  );
  }

  Widget _buildHeader(ScreenUtils screen) {
    return Row(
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
                  padding: EdgeInsets.all(screen.padding * 0.8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Icon(Icons.arrow_back, size: screen.iconSize, color: Colors.grey[700]),
                ),
              ),
              SizedBox(width: screen.padding),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: screen.padding * 1.2,
                      vertical: screen.padding * 0.8),
                  decoration: BoxDecoration(
                      color: Colors.yellow[100],
                      borderRadius: BorderRadius.circular(25)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: screen.iconSize * 0.9),
                      SizedBox(width: screen.padding * 0.3),
                      Text('$score',
                          style: TextStyle(
                              fontSize: screen.bodyFontSize * 0.9,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Giữa: số câu hỏi căn giữa tuyệt đối
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: screen.padding * 1.5,
              vertical: screen.padding * 0.8),
          decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(25)),
          child: Text('${currentQuestion + 1} / $totalQuestions',
              style: TextStyle(
                  fontSize: screen.bodyFontSize * 0.85,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700])),
        ),

        // Phải: spacer để cân bằng
        const Expanded(child: SizedBox()),
      ],
    );
  }

  Widget _buildQuestionContent(ScreenUtils screen) {
    switch (currentQ.type) {
      case QuestionType.counting:
        return _buildCountingContent(screen);
      case QuestionType.missingNumber:
        return _buildMissingNumberContent(screen);
      case QuestionType.matching:
        return _buildMatchingContent(screen);
      case QuestionType.comparing:
        return _buildComparingContent(screen);
      default:
        return const SizedBox();
    }
  }

  Widget _buildCountingContent(ScreenUtils screen) {
    // ✅ Auto-scale: số ít → to, số nhiều → tự thu nhỏ
    int count = currentQ.num1;
    double emojiSize;

    if (count <= 2) {
      emojiSize = screen.emojiSize * 1.6;
    } else if (count <= 4) {
      emojiSize = screen.emojiSize * 1.3;
    } else if (count <= 6) {
      emojiSize = screen.emojiSize * 1.1;
    } else if (count <= 9) {
      emojiSize = screen.emojiSize * 0.9;
    } else if (count <= 12) {
      emojiSize = screen.emojiSize * 0.75;
    } else {
      emojiSize = screen.emojiSize * 0.6;
    }
    
    return Column(
      children: [
        Text('Count the items',
            style: TextStyle(
                fontSize: screen.titleFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700])),
        SizedBox(height: screen.padding),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: screen.padding * 0.5,
                runSpacing: screen.padding * 0.5,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: List.generate(
                  currentQ.num1,
                  (index) => LottieEmojiWidget(
                    lottiePath: currentQ.emoji ?? 'assets/lottie/apple.json',
                    size: emojiSize,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMissingNumberContent(ScreenUtils screen) {
    return Column(
      children: [
        Text('Find the missing number',
            style: TextStyle(
                fontSize: screen.titleFontSize * 0.9,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700])),
        SizedBox(height: screen.padding),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:
                    List.generate(currentQ.sequence?.length ?? 0, (index) {
                  bool isMissing = index == currentQ.missingIndex;
                  int? value =
                      isMissing ? null : currentQ.sequence![index];
                  
                  // ✅ Tính toán kích thước dựa trên số chữ số
                  String displayText = selectedAnswer != null ? '$selectedAnswer' : '?';
                  int digitCount = displayText == '?' ? 1 : displayText.length;
                  
                  double boxWidth = screen.boxSize * 0.9;
                  double fontSize = screen.numberFontSize * 0.9;
                  
                  if (isMissing) {
                    if (digitCount >= 3) {
                      boxWidth = screen.boxSize * 1.2; // Tăng 33% cho số 3 chữ số
                      fontSize = screen.numberFontSize * 0.75;
                    } else if (digitCount == 2) {
                      boxWidth = screen.boxSize * 1.0; // Tăng 11% cho số 2 chữ số
                    }
                  }
                  
                  return Row(
                    children: [
                      isMissing
                          ? CustomPaint(
                              painter: DashedBorderPainter(
                                  color: Colors.orange[400]!,
                                  strokeWidth: 3,
                                  dashWidth: 8,
                                  dashSpace: 4),
                              child: Container(
                                width: boxWidth,
                                height: screen.boxSize * 0.9,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: [
                                        Colors.orange[100]!,
                                        Colors.orange[50]!
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight),
                                  borderRadius: BorderRadius.circular(
                                      screen.borderRadius),
                                ),
                                child: Center(
                                    child: Text(
                                        displayText,
                                        style: TextStyle(
                                            fontSize: fontSize,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange[700]))),
                              ),
                            )
                          : Container(
                              width: screen.boxSize * 0.9,
                              height: screen.boxSize * 0.9,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    colors: [
                                      Colors.blue[100]!,
                                      Colors.blue[50]!
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(
                                    screen.borderRadius),
                                border: Border.all(
                                    color: Colors.blue[400]!, width: 2),
                              ),
                              child: Center(
                                  child: Text('$value',
                                      style: TextStyle(
                                          fontSize:
                                              screen.numberFontSize * 0.9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue[700]))),
                            ),
                      if (index < (currentQ.sequence?.length ?? 0) - 1)
                        SizedBox(width: screen.padding * 0.8),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchingContent(ScreenUtils screen) {
    final numberSize = screen.numberFontSize;
    final boxHeight = screen.boxSize * 1.2;   // ✅ To hơn
    final numberBoxSize = screen.boxSize;      // ✅ To hơn (bỏ * 0.95)

    if (shuffledNumbers.isEmpty && currentQ.matchingPairs != null) {
      shuffledNumbers = List.from(currentQ.matchingPairs!);
      shuffledNumbers.shuffle();
    }
    if (emojiKeys.length != (currentQ.matchingPairs?.length ?? 0)) {
      _initMatchingKeys();
    }

    // ✅ Tính toán kích thước emoji tự động theo số lượng
    // Landscape: nhỏ hơn 20% để vừa với box ngắn hơn
    final double sizeMultiplier = screen.isLandscape ? 0.8 : 1.0;

    // ✅ Helper tính size cho từng pair riêng biệt
    double _emojiSizeForCount(int count) {
      if (count <= 2)  return screen.smallEmojiSize * 2.5 * sizeMultiplier;
      if (count <= 4)  return screen.smallEmojiSize * 2.0 * sizeMultiplier;
      if (count <= 6)  return screen.smallEmojiSize * 1.6 * sizeMultiplier;
      if (count <= 8)  return screen.smallEmojiSize * 1.2 * sizeMultiplier;
      if (count <= 10) return screen.smallEmojiSize * 0.9 * sizeMultiplier;
      return screen.smallEmojiSize * 0.65 * sizeMultiplier;
    }

    return Column(
      children: [
        // ✅ FIX: Xóa title
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: SizedBox(
                key: _painterKey,
                child: CustomPaint(
                  key: _customPaintKey,
                  painter: MatchingLinesPainter(
                    matches: matches,
                    pairs: currentQ.matchingPairs!,
                    shuffledNumbers: shuffledNumbers,
                    pairColors: pairColors,
                    emojiKeys: emojiKeys,
                    numberKeys: numberKeys,
                    painterKey: _customPaintKey,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // ✅ Trigger repaint sau khi layout xong
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() {});
                      });
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    // Left column - Emojis
                    // Portrait: 65%, Landscape: 55% để không quá dài
                    Expanded(
                      flex: screen.isLandscape ? 55 : 65,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: currentQ.matchingPairs!
                            .asMap()
                            .entries
                            .map((entry) {
                          int colorIndex = entry.key;
                          var pair = entry.value;
                          bool isMatched = matches.containsKey(pair.emoji);
                          bool isSelected = selectedEmoji == pair.emoji;

                          Color bgColor = colorIndex == 0
                              ? Colors.blue[50]!
                              : colorIndex == 1
                                  ? Colors.red[50]!
                                  : Colors.purple[50]!;

                          return GestureDetector(
                            onTap: () => _handleEmojiTap(pair.emoji),
                            child: Container(
                              key: emojiKeys[colorIndex],
                              constraints: BoxConstraints(
                                minHeight: boxHeight * 0.8,
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: screen.padding * 1.2,
                                  vertical: screen.padding * 0.6),
                              margin: EdgeInsets.only(
                                  left: screen.padding * 0.2,
                                  right: screen.padding * 0.4,
                                  top: screen.padding * 0.3,
                                  bottom: screen.padding * 0.3),
                              decoration: BoxDecoration(
                                color: isMatched
                                    ? pairColors[colorIndex].withOpacity(0.3)
                                    : (isSelected
                                        ? Colors.amber[100]
                                        : bgColor),
                                borderRadius: BorderRadius.circular(
                                    screen.borderRadius * 0.8),
                                border: Border.all(
                                  color: isMatched
                                      ? pairColors[colorIndex]
                                      : (isSelected
                                          ? Colors.amber[700]!
                                          : Colors.grey[300]!),
                                  width: isSelected || isMatched ? 3 : 2,
                                ),
                              ),
                              child: Center(
                                child: Wrap(
                                  spacing: pair.count > 6 ? 2 : 3,
                                  runSpacing: pair.count > 6 ? 2 : 3,
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: List.generate(
                                    pair.count,
                                    (i) => LottieEmojiWidget(
                                      lottiePath: pair.emoji,
                                      size: _emojiSizeForCount(pair.count), // ✅ Size riêng cho từng pair
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ).animate().slideX(begin: -0.3, end: 0, duration: 300.ms, delay: (colorIndex * 80).ms, curve: Curves.easeOut).fadeIn();
                        }).toList(),
                      ),
                    ),
                    // Right column - Numbers (chiếm 35% portrait / 45% landscape)
                    Expanded(
                      flex: screen.isLandscape ? 45 : 35,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children:
                            shuffledNumbers.asMap().entries.map((entry) {
                          int displayIndex = entry.key;
                          var pair = entry.value;
                          bool isMatched =
                              matches.containsValue(pair.number);
                          bool isSelected = selectedNumber == pair.number;

                          int originalIndex = currentQ.matchingPairs!
                              .indexWhere((p) => p.number == pair.number);

                          Color bgColor = originalIndex == 0
                              ? Colors.pink[50]!
                              : originalIndex == 1
                                  ? Colors.yellow[50]!
                                  : Colors.purple[50]!;

                          Color? matchColor;
                          if (isMatched) {
                            String matchedEmoji = matches.entries
                                .firstWhere((e) => e.value == pair.number)
                                .key;
                            int matchedIndex = currentQ.matchingPairs!
                                .indexWhere((p) => p.emoji == matchedEmoji);
                            matchColor = pairColors[matchedIndex];
                          }

                          return GestureDetector(
                            onTap: () => _handleNumberTap(pair.number),
                            child: Container(
                              key: numberKeys[displayIndex], // ✅ Key trên Container, không có margin
                              width: numberBoxSize,
                              height: numberBoxSize,
                              margin: EdgeInsets.only(
                                  left: screen.padding * 0.4,
                                  right: screen.padding * 0.2,
                                  top: screen.padding * 0.3,
                                  bottom: screen.padding * 0.3),
                              decoration: BoxDecoration(
                                color: isMatched
                                    ? matchColor!.withOpacity(0.3)
                                    : (isSelected
                                        ? Colors.amber[100]
                                        : bgColor),
                                borderRadius: BorderRadius.circular(
                                    screen.borderRadius * 0.8),
                                border: Border.all(
                                  color: isMatched
                                      ? matchColor!
                                      : (isSelected
                                          ? Colors.amber[700]!
                                          : Colors.grey[300]!),
                                  width: isSelected || isMatched ? 3 : 2,
                                ),
                              ),
                              child: Center(
                                child: Text('${pair.number}',
                                    style: TextStyle(
                                        fontSize: numberSize * 0.9,
                                        fontWeight: FontWeight.bold,
                                        color: isMatched || isSelected
                                            ? Colors.blue[700]
                                            : Colors.grey[700])),
                              ),
                            ),
                          ).animate().slideX(begin: 0.3, end: 0, duration: 300.ms, delay: (displayIndex * 80).ms, curve: Curves.easeOut).fadeIn();
                        }).toList(),
                    ),  // Column
                  ),  // Expanded flex:35
                  ],  // Row children
                      );  // Row
                    },  // LayoutBuilder builder
                  ),  // LayoutBuilder
              ),  // CustomPaint
            ),  // SizedBox
          ),  // SingleChildScrollView
        ),  // Center
        ),  // Expanded
      ],
    );
  }

  Widget _buildComparingContent(ScreenUtils screen) {
    // ✅ Auto-scale: số ít → to, số nhiều → tự thu nhỏ
    int maxCount = currentQ.num1 > currentQ.num2 ? currentQ.num1 : currentQ.num2;
    double emojiSize;

    if (maxCount <= 2) {
      emojiSize = screen.smallEmojiSize * 2.5;
    } else if (maxCount <= 4) {
      emojiSize = screen.smallEmojiSize * 2.0;
    } else if (maxCount <= 6) {
      emojiSize = screen.smallEmojiSize * 1.6;
    } else if (maxCount <= 8) {
      emojiSize = screen.smallEmojiSize * 1.2;
    } else if (maxCount <= 10) {
      emojiSize = screen.smallEmojiSize * 0.9;
    } else {
      emojiSize = screen.smallEmojiSize * 0.65;
    }

    double spacing = maxCount > 6 ? 4 : 6;
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Row with 2 emoji boxes and ? in middle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left box - First number with emoji
            Expanded(
              child: Column(
                children: [
                  // Emoji box - tự co giãn theo nội dung
                  ClipRRect(
                    borderRadius: BorderRadius.circular(screen.borderRadius),
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: screen.boxSize,      // tối thiểu
                        maxHeight: screen.boxSize * 2.5, // tối đa để không quá cao
                      ),
                      padding: EdgeInsets.all(screen.padding * 0.8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(screen.borderRadius),
                        border: Border.all(color: Colors.blue[300]!, width: 2),
                      ),
                      child: Center(
                        child: Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: List.generate(
                            currentQ.num1,
                            (i) => LottieEmojiWidget(
                              lottiePath: currentQ.emoji ?? 'assets/lottie/dog.json',
                              size: emojiSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screen.padding * 0.5),
                  // Number below
                  Text('${currentQ.num1}',
                      style: TextStyle(
                          fontSize: screen.numberFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700])),
                ],
              ),
            ),
            SizedBox(width: screen.padding),
            
            // Middle - Question mark with dashed border
            CustomPaint(
              painter: DashedBorderPainter(
                  color: Colors.blue[400]!,
                  strokeWidth: 3,
                  dashWidth: 8,
                  dashSpace: 4),
              child: Container(
                width: screen.boxSize * 0.8,
                height: screen.boxSize * 0.8,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    selectedAnswer != null 
                        ? (selectedAnswer == currentQ.num1 
                            ? '<' 
                            : selectedAnswer == currentQ.num2 
                                ? '>' 
                                : '=')
                        : '?',
                    style: TextStyle(
                        fontSize: screen.numberFontSize * 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[600]),
                  ),
                ),
              ),
            ),
            SizedBox(width: screen.padding),
            
            // Right box - Second number with emoji
            Expanded(
              child: Column(
                children: [
                  // Emoji box - tự co giãn theo nội dung
                  ClipRRect(
                    borderRadius: BorderRadius.circular(screen.borderRadius),
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: screen.boxSize,
                        maxHeight: screen.boxSize * 2.5,
                      ),
                      padding: EdgeInsets.all(screen.padding * 0.8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(screen.borderRadius),
                        border: Border.all(color: Colors.blue[300]!, width: 2),
                      ),
                      child: Center(
                        child: Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: List.generate(
                            currentQ.num2,
                            (i) => LottieEmojiWidget(
                              lottiePath: currentQ.emoji ?? 'assets/lottie/dog.json',
                              size: emojiSize,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screen.padding * 0.5),
                  // Number below
                  Text('${currentQ.num2}',
                      style: TextStyle(
                          fontSize: screen.numberFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700])),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildComparingOptions(ScreenUtils screen) {
    // 3 comparison operators: <, =, >
    final operators = [
      {'symbol': '<', 'value': currentQ.num1},  // num1 < num2
      {'symbol': '=', 'value': -1},              // num1 = num2 (use -1 as special value)
      {'symbol': '>', 'value': currentQ.num2},  // num1 > num2
    ];
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: operators.map((op) {
        String symbol = op['symbol'] as String;
        int value = op['value'] as int;
        bool isSelected = selectedAnswer == value || 
                         (symbol == '=' && selectedAnswer == -1);
        
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: screen.padding * 0.5),
          child: InkWell(
            onTap: () {
              setState(() {
                selectedAnswer = value;
              });
              _audioService.speakText(
                symbol == '<' ? 'less than' : 
                symbol == '=' ? 'equal' : 
                'greater than'
              ).catchError((_) {});
            },
            borderRadius: BorderRadius.circular(15),
            child: Ink(
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue[400] : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected ? Colors.blue[600]! : Colors.grey[300]!,
                  width: isSelected ? 3 : 2,
                ),
              ),
              child: Container(
                width: screen.buttonSize,
                height: screen.buttonSize,
                child: Center(
                  child: Text(
                    symbol,
                    style: TextStyle(
                      fontSize: screen.numberFontSize * 1.2,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.blue[700],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAnswerOptions(ScreenUtils screen) {
    return Wrap(
      spacing: screen.padding,
      runSpacing: screen.padding,
      alignment: WrapAlignment.center,
      children: currentQ.options.asMap().entries.map((entry) {
        int index = entry.key;
        int option = entry.value;
        bool isSelected = selectedAnswer == option;
        return GestureDetector(
          onTap: () async {
            setState(() => selectedAnswer = option);
            await _audioService.speakNumber(option);
          },
          child: Container(
            width: screen.buttonSize,
            height: screen.buttonSize,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.blue[50],
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.blue, width: isSelected ? 3 : 1),
            ),
            child: Center(
              child: Text('$option',
                  style: TextStyle(
                      fontSize: screen.numberFontSize * 0.9,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.blue)),
            ),
          ),
        )
            .animate()
            .scale(
              begin: const Offset(0.5, 0.5),
              end: const Offset(1, 1),
              duration: 300.ms,
              delay: (index * 60).ms,
              curve: Curves.elasticOut,
            )
            .animate(target: isSelected ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.15, 1.15),
              duration: 150.ms,
              curve: Curves.easeOut,
            );
      }).toList(),
    );
  }

  Widget _buildResetButton(ScreenUtils screen) {
    return ElevatedButton.icon(
      onPressed: _resetMatches,
      icon: Icon(Icons.refresh, size: screen.iconSize * 0.8),
      label: Text(
        'Nối lại',
        style: TextStyle(
          fontSize: screen.bodyFontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange[100],
        foregroundColor: Colors.orange[800],
        padding: EdgeInsets.symmetric(
          horizontal: screen.padding * 2,
          vertical: screen.padding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        elevation: 2,
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0, duration: 300.ms);
  }

  Widget _buildCheckButton(ScreenUtils screen) {
    return AnimatedCheckButton(
      onTap: () {
        debugPrint('🔘 CHECK button tapped');
        checkAnswer();
      },
      fontSize: screen.bodyFontSize * 1.2,
      verticalPadding: screen.padding * 1.2,
    ).animate()
      .slideY(begin: 0.3, end: 0, duration: 400.ms, curve: Curves.easeOut)
      .fadeIn(duration: 400.ms);
  }

  Widget _buildConfetti() {
    return Align(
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
    );
  }
}

// ✅ MatchingLinesPainter dùng GlobalKey + painterKey để lấy tọa độ thực
class MatchingLinesPainter extends CustomPainter {
  final Map<String, int> matches;
  final List<MatchingPair> pairs;
  final List<MatchingPair> shuffledNumbers;
  final List<Color> pairColors;
  final List<GlobalKey> emojiKeys;
  final List<GlobalKey> numberKeys;
  final GlobalKey painterKey;

  MatchingLinesPainter({
    required this.matches,
    required this.pairs,
    required this.shuffledNumbers,
    required this.pairColors,
    required this.emojiKeys,
    required this.numberKeys,
    required this.painterKey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final painterCtx = painterKey.currentContext;
    if (painterCtx == null) return;
    final painterBox = painterCtx.findRenderObject() as RenderBox?;
    if (painterBox == null) return;

    for (var entry in matches.entries) {
      int leftIndex = pairs.indexWhere((p) => p.emoji == entry.key);
      if (leftIndex == -1 || leftIndex >= emojiKeys.length) continue;

      int rightIndex =
          shuffledNumbers.indexWhere((p) => p.number == entry.value);
      if (rightIndex == -1 || rightIndex >= numberKeys.length) continue;

      final emojiCtx = emojiKeys[leftIndex].currentContext;
      final numberCtx = numberKeys[rightIndex].currentContext;
      if (emojiCtx == null || numberCtx == null) continue;

      final emojiBox = emojiCtx.findRenderObject() as RenderBox?;
      final numberBox = numberCtx.findRenderObject() as RenderBox?;
      if (emojiBox == null || numberBox == null) continue;

      // ✅ Lấy tọa độ global của từng box (không tính margin vì key đặt trên Container)
      final emojiGlobal = emojiBox.localToGlobal(Offset.zero);
      final numberGlobal = numberBox.localToGlobal(Offset.zero);

      // ✅ Điểm bắt đầu: viền PHẢI của emoji box, giữa chiều cao
      final startGlobal = Offset(
        emojiGlobal.dx + emojiBox.size.width,
        emojiGlobal.dy + emojiBox.size.height / 2,
      );

      // ✅ Điểm kết thúc: viền TRÁI của number box, giữa chiều cao
      final endGlobal = Offset(
        numberGlobal.dx,
        numberGlobal.dy + numberBox.size.height / 2,
      );

      // ✅ Convert về tọa độ local của CustomPaint canvas
      final painterGlobal = painterBox.localToGlobal(Offset.zero);
      final start = startGlobal - painterGlobal;
      final end = endGlobal - painterGlobal;

      final paint = Paint()
        ..color = pairColors[leftIndex]
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // ✅ Vẽ đường tròn nhỏ tại điểm đầu và cuối để "cắm" vào viền box
      canvas.drawCircle(start, 4, Paint()..color = pairColors[leftIndex]);
      canvas.drawCircle(end, 4, Paint()..color = pairColors[leftIndex]);

      final path = Path();
      path.moveTo(start.dx, start.dy);

      final dx = end.dx - start.dx;
      final dy = end.dy - start.dy;

      if (dy.abs() < 10) {
        // Gần như nằm ngang → vẽ thẳng
        path.lineTo(end.dx, end.dy);
      } else {
        // ✅ Bezier tự nhiên hơn: control point nằm ngang từ 2 đầu
        // CP1: đi ngang từ start một đoạn 45% dx
        // CP2: đi ngang từ end một đoạn 45% dx (ngược chiều)
        final cpOffset = dx.abs() * 0.45;
        path.cubicTo(
          start.dx + cpOffset, start.dy,  // CP1: ngang phải từ start
          end.dx - cpOffset, end.dy,       // CP2: ngang trái từ end
          end.dx, end.dy,
        );
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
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
        const Radius.circular(15),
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
                metric.extractPath(distance, metric.length), Offset.zero);
          }
          break;
        }

        if (draw) {
          dashPath.addPath(
              metric.extractPath(distance, end), Offset.zero);
        }

        distance = end;
        draw = !draw;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
