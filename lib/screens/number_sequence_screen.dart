import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/progress_service.dart';
import 'result_screen.dart';

class NumberSequenceScreen extends StatefulWidget {
  const NumberSequenceScreen({super.key});

  @override
  State<NumberSequenceScreen> createState() => _NumberSequenceScreenState();
}

class _NumberSequenceScreenState extends State<NumberSequenceScreen> {
  late AudioService _audioService;
  int currentNumber = 0;
  bool isAnimating = true;
  List<int> visibleNumbers = [];

  @override
  void initState() {
    super.initState();
    _audioService = AudioService();
    _startSequence();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  void _startSequence() async {
    setState(() {
      currentNumber = 0;
      isAnimating = true;
      visibleNumbers = [];
    });

    for (int i = 0; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        setState(() {
          visibleNumbers.add(i);
          currentNumber = i;
        });
        await _audioService.speakNumber(i);
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    if (mounted) {
      setState(() {
        isAnimating = false;
      });
      await ProgressService.markLevelCompleted('number_sequence');
    }
  }

  void _navigateToResult() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ResultScreen(
          score: 10,
          totalQuestions: 10,
          levelTitle: 'NUMBER SEQUENCE',
          levelId: 'number_sequence',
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

    return result ?? false;
  }

  Future<bool> _onWillPop() async {
    return await _askExitConfirmation();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    final padding = isLandscape ? size.height * 0.03 : size.width * 0.04;

    final colors = [
      Colors.pink[400]!,
      Colors.orange[600]!,
      Colors.yellow[700]!,
      Colors.green[500]!,
      Colors.teal[400]!,
      Colors.blue[400]!,
      Colors.purple[400]!,
      Colors.red[600]!,
      Colors.brown[500]!,
      Colors.indigo[600]!,
      Colors.pink[600]!,
    ];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              // Header
              Row(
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
                      child: Icon(
                        Icons.arrow_back,
                        size: isLandscape ? 20 : 24,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'NUMBER SEQUENCE',
                    style: TextStyle(
                      fontSize: isLandscape ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(width: isLandscape ? 40 : 48),
                ],
              ),
              SizedBox(height: padding * 2),

              // Content
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(padding * 1.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.amber, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Numbers 0 - 10',
                        style: TextStyle(
                          fontSize: isLandscape ? 28 : 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      SizedBox(height: padding * 0.5),
                      Text(
                        'Tap a number to hear it',
                        style: TextStyle(
                          fontSize: isLandscape ? 14 : 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: padding * 2),

                      Expanded(
                        child: Center(
                          child: isLandscape
                              ? SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(11, (index) {
                                      final isVisible = visibleNumbers.contains(index);
                                      final boxSize = (size.height * 0.15).clamp(70.0, 90.0);
                                      final fontSize = (size.height * 0.08).clamp(35.0, 45.0);
                                      return Padding(
                                        padding: EdgeInsets.symmetric(horizontal: padding * 0.4),
                                        child: _buildNumberBox(index, isVisible, boxSize, fontSize, colors),
                                      );
                                    }),
                                  ),
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final availableWidth = constraints.maxWidth;
                                    final spacing = (availableWidth * 0.015).clamp(6.0, 12.0);
                                    final totalSpacing = spacing * 6;
                                    final boxSize = ((availableWidth - totalSpacing) / 5).clamp(50.0, 100.0);
                                    final fontSize = (boxSize * 0.5).clamp(24.0, 50.0);

                                    return SingleChildScrollView(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: spacing),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: List.generate(5, (index) {
                                                final isVisible = visibleNumbers.contains(index);
                                                return _buildNumberBox(index, isVisible, boxSize, fontSize, colors);
                                              }),
                                            ),
                                          ),
                                          SizedBox(height: spacing * 1.5),
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: spacing),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: List.generate(5, (index) {
                                                final actualIndex = index + 5;
                                                final isVisible = visibleNumbers.contains(actualIndex);
                                                return _buildNumberBox(actualIndex, isVisible, boxSize, fontSize, colors);
                                              }),
                                            ),
                                          ),
                                          SizedBox(height: spacing * 1.5),
                                          _buildNumberBox(10, visibleNumbers.contains(10), boxSize, fontSize, colors),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: padding * 1.5),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _startSequence,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: isLandscape ? 12 : 16),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: Colors.blue[400]!, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.replay, color: Colors.blue[700], size: isLandscape ? 20 : 24),
                            SizedBox(width: padding * 0.5),
                            Text('Replay', style: TextStyle(fontSize: isLandscape ? 16 : 18, fontWeight: FontWeight.bold, color: Colors.blue[700])),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: padding),
                  if (!isAnimating)
                    Expanded(
                      child: GestureDetector(
                        onTap: _navigateToResult,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: isLandscape ? 12 : 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Colors.green[400]!, Colors.green[600]!]),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, color: Colors.white, size: isLandscape ? 20 : 24),
                              SizedBox(width: padding * 0.5),
                              Text('Done', style: TextStyle(fontSize: isLandscape ? 16 : 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildNumberBox(int index, bool isVisible, double boxSize, double fontSize, List<Color> colors) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: GestureDetector(
        onTap: isVisible ? () => _audioService.speakNumber(index) : null,
        child: Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: isVisible ? colors[index] : Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
            boxShadow: isVisible
                ? [BoxShadow(color: colors[index].withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5))]
                : [],
          ),
          child: Center(
            child: Text(
              isVisible ? '$index' : '',
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
