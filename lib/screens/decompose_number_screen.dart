import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../models/level_model.dart';
import '../services/audio_service.dart';
import '../utils/screen_utils.dart';
import '../utils/emoji_helper.dart';
import '../widgets/lottie_emoji_widget.dart';
import '../widgets/animated_check_button.dart';
import 'result_screen.dart';

class DecomposeNumberScreen extends StatefulWidget {
  final Level level;

  const DecomposeNumberScreen({super.key, required this.level});

  @override
  State<DecomposeNumberScreen> createState() => _DecomposeNumberScreenState();
}

class _DecomposeNumberScreenState extends State<DecomposeNumberScreen> {
  int score = 0;
  int currentQuestion = 0;
  late int totalQuestions;
  int? selectedAnswer;

  late List<DecomposeQuestion> questions;
  late DecomposeQuestion currentQ;
  late AudioService _audioService;
  late ConfettiController _confettiController;
  late String randomEmoji;
  
  bool _isProcessing = false; // ✅ FIX: Ngăn spam button

  @override
  void initState() {
    super.initState();
    _audioService = AudioService();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 800));
    totalQuestions = widget.level.numberOfQuestions;
    
    // Random emoji for this level
    randomEmoji = EmojiHelper.getRandomFruitEmoji();
    
    questions = _generateQuestions();
    currentQ = questions[currentQuestion];
    _speakQuestion();
  }

  @override
  void dispose() {
    _audioService.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  List<DecomposeQuestion> _generateQuestions() {
    final List<DecomposeQuestion> qs = [];
    for (int i = 0; i < totalQuestions; i++) {
      qs.add(_generateQuestionFromLevel());
    }
    return qs;
  }

  DecomposeQuestion _generateQuestionFromLevel() {
    final random = Random();
    final minTarget = widget.level.minNumber < 2 ? 2 : widget.level.minNumber;
    final maxTarget = widget.level.maxNumber;

    // Random target trong range
    final target = minTarget + random.nextInt(maxTarget - minTarget + 1);

    // Random part1 từ 1 đến target-1
    final part1 = 1 + random.nextInt(target - 1);
    final part2 = target - part1;

    // Random ẩn part1 hoặc part2
    final hiddenPos = random.nextBool() ? 0 : 1;
    final correctAnswer = hiddenPos == 0 ? part1 : part2;

    final options = _generateOptions(correctAnswer, target);

    return DecomposeQuestion(
      target: target,
      parts: [part1, part2],
      hiddenPosition: hiddenPos,
      correctAnswer: correctAnswer,
      options: options,
    );
  }

  List<int> _generateOptions(int correct, int target) {
    final Set<int> opts = {correct};
    
    // Tạo options dựa trên loại số
    if (correct >= 100) {
      // Hàng trăm: 100, 200, 300, 400, 500, 600
      for (int i = 1; i <= 9 && opts.length < 6; i++) {
        opts.add(i * 100);
      }
    } else if (correct >= 10) {
      // Hàng chục: 10, 20, 30, 40, 50, 60
      for (int i = 1; i <= 9 && opts.length < 6; i++) {
        opts.add(i * 10);
      }
    } else {
      // Hàng đơn vị: 0-9
      for (int i = 0; i <= 9 && opts.length < 6; i++) {
        opts.add(i);
      }
    }
    
    final list = opts.toList();
    list.shuffle();
    return list.take(6).toList();
  }

  void _speakQuestion() async {
    await _audioService.speakText('Find the missing number');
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
        setState(() {
          score++;
        });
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
        _isProcessing = false; // ✅ Unlock button
      });
      _speakQuestion();
    } else {
      _navigateToResult();
    }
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

  Future<bool> _askExitConfirmation() async {
    final bool? result = await showGeneralDialog<bool>(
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

    return result ?? false;
  }

  Future<bool> _onWillPop() async {
    return await _askExitConfirmation();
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
                  _buildAnswerOptions(screen),
                  SizedBox(height: screen.padding * 1.5),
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
                  child: Icon(Icons.arrow_back,
                      size: screen.iconSize, color: Colors.grey[700]),
                ),
              ),
              SizedBox(width: screen.padding),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: screen.padding * 1.2,
                    vertical: screen.padding * 0.8),
                decoration: BoxDecoration(
                    color: Colors.yellow[100],
                    borderRadius: BorderRadius.circular(25)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star,
                        color: Colors.amber, size: screen.iconSize * 0.9),
                    SizedBox(width: screen.padding * 0.3),
                    Text('$score',
                        style: TextStyle(
                            fontSize: screen.bodyFontSize * 0.9,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Giữa: số câu hỏi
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

        // Phải: spacer cân bằng
        const Expanded(child: SizedBox()),
      ],
    );
  }

  // ✅ Helper: tính emoji size tự động, landscape to hơn portrait
  double _calcEmojiSize(ScreenUtils screen, int count) {
    // Landscape: box rộng hơn nên emoji cần to hơn
    final base = screen.isLandscape
        ? screen.smallEmojiSize * 1.6  // landscape: nhân thêm 1.6x
        : screen.smallEmojiSize;

    if (count > 100) return base * 0.25;
    if (count > 50)  return base * 0.35;
    if (count > 30)  return base * 0.45;
    if (count > 20)  return base * 0.60;
    if (count > 10)  return base * 0.85;
    if (count > 5)   return base * 1.4;
    if (count > 2)   return base * 1.8;
    return base * 2.2; // 1-2 emoji: rất to
  }

  Widget _buildQuestionContent(ScreenUtils screen) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Xóa title "Find the missing number"
          
          // Visual representation with connecting lines
          _buildVisualRepresentation(screen),
        ],
      ),
    );
  }

  Widget _buildVisualRepresentation(ScreenUtils screen) {
    return CustomPaint(
      painter: ConnectingLinesPainter(),
      child: Column(
        children: [
          // Top box: Target number with all emoji
          _buildTargetBox(screen),
          
          SizedBox(height: screen.padding * 3),
          
          // Bottom boxes: Parts with emoji
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < currentQ.parts.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: screen.padding * 0.5),
                    child: i == currentQ.hiddenPosition
                        ? _buildHiddenBox(screen)
                        : _buildKnownBox(screen, currentQ.parts[i]),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTargetBox(ScreenUtils screen) {
    int count = currentQ.target;
    double emojiSize = _calcEmojiSize(screen, count);
    double spacing = count > 30 ? 2 : (count > 10 ? 3 : 4);
    
    return Column(
      children: [
        // Number box ở ngoài phía trên - HÌNH VUÔNG
        Container(
          width: screen.boxSize * 1.2, // Hình vuông
          height: screen.boxSize * 1.2, // Hình vuông
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blue[400]!, width: 3),
          ),
          child: Center(
            child: Text('$count',
                style: TextStyle(
                    fontSize: screen.titleFontSize * 1.2,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700])),
          ),
        ),
        SizedBox(height: screen.padding * 0.5), // Khoảng cách nhỏ
        // Box emoji
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(screen.padding * 1.5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: List.generate(
              count,
              (index) => LottieEmojiWidget(
                lottiePath: randomEmoji,
                size: emojiSize,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHiddenBox(ScreenUtils screen) {
    String displayText = selectedAnswer != null ? '$selectedAnswer' : '?';
    int count = selectedAnswer ?? 0;
    double emojiSize = _calcEmojiSize(screen, count);
    double spacing = count > 30 ? 2 : (count > 10 ? 3 : 4);
    
    return Column(
      children: [
        // Box with emoji (shows when answer is selected)
        Container(
          width: double.infinity,
          height: screen.boxSize * 2,
          padding: EdgeInsets.all(screen.padding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: selectedAnswer != null
              ? Center(
                  child: Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: List.generate(
                      selectedAnswer!,
                      (index) => LottieEmojiWidget(
                        lottiePath: randomEmoji,
                        size: emojiSize,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(height: screen.padding * 0.5), // Khoảng cách nhỏ
        // Number box with ? - BÊN NGOÀI phía dưới - HÌNH VUÔNG
        CustomPaint(
          painter: DashedBorderPainter(
              color: Colors.orange[400]!,
              strokeWidth: 3,
              dashWidth: 8,
              dashSpace: 4,
              borderRadius: 20),
          child: Container(
            width: screen.boxSize * 1.2, // Hình vuông
            height: screen.boxSize * 1.2, // Hình vuông
            decoration: BoxDecoration(
              color: Colors.yellow[50],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(displayText,
                  style: TextStyle(
                      fontSize: screen.titleFontSize * 1.2,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700])),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKnownBox(ScreenUtils screen, int number) {
    double emojiSize = _calcEmojiSize(screen, number);
    double spacing = number > 30 ? 2 : (number > 10 ? 3 : 4);
    
    return Column(
      children: [
        // Box with emoji
        Container(
          width: double.infinity,
          height: screen.boxSize * 2,
          padding: EdgeInsets.all(screen.padding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: List.generate(
                number,
                (index) => LottieEmojiWidget(
                  lottiePath: randomEmoji,
                  size: emojiSize,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: screen.padding * 0.5), // Khoảng cách nhỏ
        // Number box - BÊN NGOÀI phía dưới - HÌNH VUÔNG
        Container(
          width: screen.boxSize * 1.2, // Hình vuông
          height: screen.boxSize * 1.2, // Hình vuông
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.orange[400]!, width: 3),
          ),
          child: Center(
            child: Text('$number',
                style: TextStyle(
                    fontSize: screen.titleFontSize * 1.2,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700])),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerOptions(ScreenUtils screen) {
    // ✅ FIX: Giảm kích thước button
    final buttonSize = screen.buttonSize * 0.8; // Nhỏ hơn 20%
    final fontSize = screen.numberFontSize * 0.75; // Font nhỏ hơn 25%
    
    return Wrap(
      spacing: screen.padding * 0.8,
      runSpacing: screen.padding * 0.8,
      alignment: WrapAlignment.center,
      children: currentQ.options.asMap().entries.map((entry) {
        int index = entry.key;
        int option = entry.value;
        bool isSelected = selectedAnswer == option;
        return InkWell(
          onTap: () async {
            setState(() {
              selectedAnswer = option;
            });
            await _audioService.speakNumber(option);
          },
          borderRadius: BorderRadius.circular(buttonSize / 2),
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
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.blue,
                ),
              ),
            ),
          ),
        ).animate().scale(
              begin: const Offset(0.5, 0.5),
              end: const Offset(1, 1),
              duration: 300.ms,
              delay: (index * 60).ms,
              curve: Curves.elasticOut,
            );
      }).toList(),
    );
  }

  Widget _buildCheckButton(ScreenUtils screen) {
    return AnimatedCheckButton(
      onTap: checkAnswer,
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

class DecomposeQuestion {
  final int target;
  final List<int> parts;
  final int hiddenPosition;
  final int correctAnswer;
  final List<int> options;

  DecomposeQuestion({
    required this.target,
    required this.parts,
    required this.hiddenPosition,
    required this.correctAnswer,
    required this.options,
  });
}

class ConnectingLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw lines from top box to bottom boxes
    final topCenter = Offset(size.width / 2, size.height * 0.35);
    
    // Line to left box
    final leftBottom = Offset(size.width * 0.25, size.height * 0.65);
    canvas.drawLine(topCenter, leftBottom, paint);
    
    // Line to right box
    final rightBottom = Offset(size.width * 0.75, size.height * 0.65);
    canvas.drawLine(topCenter, rightBottom, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
    this.borderRadius = 15,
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
        Radius.circular(borderRadius),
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
          dashPath.addPath(metric.extractPath(distance, end), Offset.zero);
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
