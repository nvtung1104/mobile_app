import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/progress_service.dart';
import '../services/history_service.dart';
import '../models/history_record.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final String levelTitle;
  final String levelId;

  const ResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.levelTitle,
    required this.levelId,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late AudioService _audioService;
  bool _showCelebrationGif = false;

  @override
  void initState() {
    super.initState();
    _audioService = AudioService();
    _speakResult();
    _saveProgress();
    _saveHistory(); // ✅ Lưu history
    _showCelebrationIfPerfect();
  }

  Future<void> _saveHistory() async {
    try {
      final historyService = HistoryService();
      final record = HistoryRecord(
        levelId: widget.levelId,
        levelTitle: widget.levelTitle,
        score: widget.score,
        totalQuestions: widget.totalQuestions,
        completedAt: DateTime.now(),
      );
      await historyService.saveHistoryRecord(record);
      print('✅ History saved: ${widget.levelTitle} - ${widget.score}/${widget.totalQuestions}');
    } catch (e) {
      print('❌ Error saving history: $e');
    }
  }

  void _showCelebrationIfPerfect() async {
    // Show GIF for 4 seconds if score is 100%
    if (widget.score == widget.totalQuestions) {
      setState(() {
        _showCelebrationGif = true;
      });
      
      await Future.delayed(const Duration(seconds: 4));
      
      if (mounted) {
        setState(() {
          _showCelebrationGif = false;
        });
      }
    }
  }

  void _saveProgress() async {
    // Mark level as completed if score is 100%
    if (widget.score == widget.totalQuestions) {
      await ProgressService.markLevelCompleted(widget.levelId);
      print('✓ Level completed and saved: ${widget.levelId}');
      
      // Verify it was saved
      final isCompleted = await ProgressService.isLevelCompleted(widget.levelId);
      print('✓ Verification - Level ${widget.levelId} is completed: $isCompleted');
    } else {
      print('✗ Level not completed: ${widget.score}/${widget.totalQuestions}');
    }
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  void _speakResult() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final percentage = (widget.score / widget.totalQuestions * 100).round();
    final isPerfect = widget.score == widget.totalQuestions;
    final isGood = percentage >= 70;
    
    if (isPerfect) {
      await _audioService.speakPerfect();
    } else if (isGood) {
      await _audioService.speakGreatJob();
    } else {
      await _audioService.speakKeepTrying();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    final percentage = (widget.score / widget.totalQuestions * 100).round();
    final isPerfect = widget.score == widget.totalQuestions;
    final isGood = percentage >= 70;
    
    return Scaffold(
      body: Stack(
        children: [
          // Main content
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.purple[100]!,
                  Colors.blue[50]!,
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(isLandscape ? 20 : 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Emoji
                        Text(
                          isPerfect ? '🎉' : isGood ? '😊' : '💪',
                          style: TextStyle(fontSize: isLandscape ? 70 : 100),
                        ),
                        SizedBox(height: isLandscape ? 20 : 30),
                        
                        // Title
                        Text(
                          isPerfect ? 'Perfect!' : isGood ? 'Great Job!' : 'Keep Trying!',
                          style: TextStyle(
                            fontSize: isLandscape ? 30 : 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                        SizedBox(height: isLandscape ? 15 : 20),
                        
                        // Score card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(isLandscape ? 20 : 30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                widget.levelTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isLandscape ? 14 : 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: isLandscape ? 15 : 20),
                              // ✅ FittedBox để tự scale theo màn hình
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${widget.score}',
                                      style: TextStyle(
                                        fontSize: isLandscape ? 45 : 60,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[600],
                                      ),
                                    ),
                                    Text(
                                      ' / ${widget.totalQuestions}',
                                      style: TextStyle(
                                        fontSize: isLandscape ? 30 : 40,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: isLandscape ? 5 : 10),
                              Text(
                                '$percentage%',
                                style: TextStyle(
                                  fontSize: isLandscape ? 24 : 30,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isLandscape ? 30 : 50),
                        
                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  // Pop result screen, then pop quiz screen to go back to level screen
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: isLandscape ? 12 : 18,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Back',
                                      style: TextStyle(
                                        fontSize: isLandscape ? 16 : 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  // Pop twice to go back to level screen
                                  // User can tap the level again to start fresh
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: isLandscape ? 12 : 18,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.blue[400]!, Colors.blue[600]!],
                                    ),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Play Again',
                                      style: TextStyle(
                                        fontSize: isLandscape ? 16 : 20,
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Full screen celebration GIF overlay (only shows for 4 seconds when perfect score)
          if (_showCelebrationGif)
            Container(
              color: Colors.white,
              child: Center(
                child: SizedBox(
                  width: size.width * 0.7,
                  height: size.width * 0.7,
                  child: Image.asset(
                    'assets/animations/celebration.gif',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback if GIF not found - show large emoji
                      return Center(
                        child: Text(
                          '🎉\n🎊\n✨',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isLandscape ? 60 : 80,
                            height: 1.2,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
