import 'package:flutter/material.dart';
import '../models/level_model.dart';
import '../models/question_model.dart';
import '../models/topic_tab.dart';
import '../services/progress_service.dart';
import 'quiz_screen.dart';
import 'number_sequence_screen.dart';
import 'quantity_quiz_screen.dart';
import 'decompose_number_screen.dart';
import 'dubbing_screen.dart';

// ✅ Main widget with bottom navigation (kept for backward compatibility)
class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: LevelScreenContent(),
    );
  }
}

// ✅ Content only (used in MainScreen)
class LevelScreenContent extends StatefulWidget {
  final Function(bool)? onScrollChanged; // ✅ Callback để thông báo scroll state
  
  const LevelScreenContent({super.key, this.onScrollChanged});

  @override
  State<LevelScreenContent> createState() => _LevelScreenContentState();
}

class _LevelScreenContentState extends State<LevelScreenContent> {
  TopicTab selectedTab = TopicTab.quantity;
  Set<String> completedLevels = {};
  
  // ✅ Scroll controller để theo dõi scroll
  final ScrollController _scrollController = ScrollController();
  bool _isScrollingDown = false;
  double _lastScrollOffset = 0;

  final Map<TopicTab, List<Level>> levelsByTab = {
    TopicTab.quantity: [
      Level(
        id: 'counting',
        title: 'COUNTING',
        icon: '🐱',
        questionType: QuestionType.counting,
        numberOfQuestions: 10,
      ),
      Level(
        id: 'number_sequence',
        title: 'NUMBER SEQUENCE',
        icon: '🐱',
        questionType: QuestionType.numberSequence,
        numberOfQuestions: 10,
      ),
      Level(
        id: 'missing_number',
        title: 'MISSING NUMBER',
        icon: '🐱',
        questionType: QuestionType.missingNumber,
        numberOfQuestions: 10,
      ),
      Level(
        id: 'matching',
        title: 'MATCHING',
        icon: '🐱',
        questionType: QuestionType.matching,
        numberOfQuestions: 10,
      ),
      Level(
        id: 'comparing',
        title: 'COMPARING',
        icon: '🐱',
        questionType: QuestionType.comparing,
        numberOfQuestions: 10,
      ),
    ],
    TopicTab.nineLevels: [
      Level(
        id: 'level_1',
        title: 'LEVEL 1',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 1,
        maxNumber: 6,
        numberOfQuestions: 20,
        // answer hidden (A+B=?)
      ),
      Level(
        id: 'level_2',
        title: 'LEVEL 2',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 1,
        maxNumber: 6,
        includeHiddenNumber: true,  // ẩn số (?+3=5, 2+?=5, 5-?=2)
        numberOfQuestions: 20,
      ),
      Level(
        id: 'level_3',
        title: 'LEVEL 3',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 6,
        maxNumber: 10,
        numberOfQuestions: 20,
        // answer hidden (7+2=?, 10-3=?)
      ),
      Level(
        id: 'level_4',
        title: 'LEVEL 4',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 6,
        maxNumber: 10,
        includeHiddenNumber: true,  // ẩn số (?+2=8, 6+?=9, 9-?=3)
        numberOfQuestions: 20,
      ),
      Level(
        id: 'level_5',
        title: 'LEVEL 5',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 10,
        maxNumber: 20,
        numberOfQuestions: 20,
        // answer hidden (12+5=?, 18-4=?)
      ),
      Level(
        id: 'level_6',
        title: 'LEVEL 6',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 10,
        maxNumber: 20,
        includeHiddenNumber: true,  // ẩn số (?+6=15, 13+?=19, 20-?=11)
        numberOfQuestions: 20,
      ),
      Level(
        id: 'level_7',
        title: 'LEVEL 7',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 20,
        maxNumber: 100,
        withCarry: false,           // no carry (34+25=?, 58-24=?)
        numberOfQuestions: 20,
      ),
      Level(
        id: 'level_8',
        title: 'LEVEL 8',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 20,
        maxNumber: 100,
        includeHiddenNumber: true,  // ẩn số (?+23=57, 41+?=68, 73-?=31)
        withCarry: false,           // no carry
        numberOfQuestions: 20,
      ),
      Level(
        id: 'level_9',
        title: 'LEVEL 9',
        icon: '🐱',
        questionType: QuestionType.mixed,
        minNumber: 20,
        maxNumber: 100,
        includeHiddenNumber: true,  // ẩn số (?+18=45, 27+?=52, 61-?=34)
        withCarry: true,            // with carry/borrow
        numberOfQuestions: 20,
      ),
    ],
    TopicTab.decompose: [
      Level(
        id: 'decompose_tens_1',
        title: 'TÁCH SỐ 1-20',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 20,
      ),
      Level(
        id: 'decompose_tens_2',
        title: 'TÁCH SỐ 20-50',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 20,
      ),
      Level(
        id: 'decompose_tens_3',
        title: 'TÁCH SỐ 50-100',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 20,
      ),
      Level(
        id: 'decompose_hundreds_1',
        title: 'TÁCH SỐ (100-999) - 1',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 10,
        isLocked: true,
      ),
      Level(
        id: 'decompose_hundreds_2',
        title: 'TÁCH SỐ (100-999) - 2',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 10,
        isLocked: true,
      ),
      Level(
        id: 'decompose_hundreds_3',
        title: 'TÁCH SỐ (100-999) - 3',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 10,
        isLocked: true,
      ),
      Level(
        id: 'decompose_hundreds_4',
        title: 'TÁCH SỐ (100-999) - MIX',
        icon: '🐱',
        questionType: QuestionType.decompose,
        numberOfQuestions: 10,
        isLocked: true,
      ),
    ],
    TopicTab.compose: [],
    TopicTab.dubbing: [],
  };

  @override
  void initState() {
    super.initState();
    _loadCompletedLevels();
    
    // ✅ Lắng nghe scroll để ẩn/hiện tabs và bottom nav (chỉ khi landscape)
    _scrollController.addListener(() {
      final currentOffset = _scrollController.offset;
      final isScrollingDown = currentOffset > _lastScrollOffset && currentOffset > 50;
      final isScrollingUp = currentOffset < _lastScrollOffset;
      
      if (isScrollingDown && !_isScrollingDown) {
        setState(() {
          _isScrollingDown = true;
        });
        widget.onScrollChanged?.call(true); // ✅ Thông báo cho MainScreen
      } else if (isScrollingUp && _isScrollingDown) {
        setState(() {
          _isScrollingDown = false;
        });
        widget.onScrollChanged?.call(false); // ✅ Thông báo cho MainScreen
      }
      
      _lastScrollOffset = currentOffset;
    });
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadCompletedLevels() async {
    final completed = await ProgressService.getCompletedLevels();
    print('Loaded completed levels: $completed');
    setState(() {
      completedLevels = completed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    
    return Container(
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
        child: Column(
          children: [
            // ✅ Tabs với animation trượt lên/xuống + thu nhỏ height (chỉ khi landscape)
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: SizedBox(
                height: (isLandscape && _isScrollingDown) ? 0 : null,
                child: ClipRect(
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    offset: (isLandscape && _isScrollingDown) ? const Offset(0, -1) : Offset.zero,
                    child: Padding(
                      padding: EdgeInsets.all(isLandscape ? 8 : 20),
                      child: Column(
                        children: [
                          if (!isLandscape)
                            Text(
                              'MATH PROGRAM FOR AGES 3-8',
                              style: TextStyle(
                                fontSize: size.width * 0.045,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                                letterSpacing: 1,
                              ),
                            ),
                          if (!isLandscape) SizedBox(height: 20),
                          
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: TopicTab.values.map((tab) {
                                bool isSelected = selectedTab == tab;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedTab = tab;
                                    });
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(right: isLandscape ? 6 : 10),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isLandscape ? 12 : 24,
                                      vertical: isLandscape ? 6 : 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue[400]
                                          : Colors.white.withOpacity(0.7),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue[600]!
                                            : Colors.grey[300]!,
                                        width: 2,
                                      ),
                                    ),
                                    child: Text(
                                      tab.title,
                                      style: TextStyle(
                                        fontSize: isLandscape ? 11 : 14,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: selectedTab == TopicTab.dubbing
                  // ✅ Tab Lồng tiếng: navigate đến DubbingScreen
                  ? Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DubbingScreen(),
                            ),
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.all(isLandscape ? 16 : 24),
                          padding: EdgeInsets.all(isLandscape ? 24 : 32),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.purple[300]!, Colors.blue[300]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.mic_rounded,
                                  size: isLandscape ? 48 : 64,
                                  color: Colors.white),
                              SizedBox(height: isLandscape ? 12 : 16),
                              Text(
                                'Lồng tiếng',
                                style: TextStyle(
                                  fontSize: isLandscape ? 20 : 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: isLandscape ? 6 : 8),
                              Text(
                                'Nhấn để bắt đầu',
                                style: TextStyle(
                                  fontSize: isLandscape ? 13 : 15,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : levelsByTab[selectedTab]!.isEmpty
                  ? Center(
                      child: Text(
                        'Coming soon!',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.grey[600],
                        ),
                      ),
                    )
                  : GridView.builder(
                      controller: _scrollController, // ✅ Thêm scroll controller
                      padding: EdgeInsets.all(isLandscape ? 8 : 20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isLandscape ? 4 : (size.width > 600 ? 3 : 2),
                        childAspectRatio: isLandscape ? 1.0 : 1.1, // ✅ Tăng từ 1.2 → 1.1 để card cao hơn
                        crossAxisSpacing: isLandscape ? 10 : 15,
                        mainAxisSpacing: isLandscape ? 10 : 15,
                      ),
                      itemCount: levelsByTab[selectedTab]!.length,
                      itemBuilder: (context, index) {
                        final level = levelsByTab[selectedTab]![index];
                        return _buildLevelCard(context, level, isLandscape);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, Level level, bool isLandscape) {
    return GestureDetector(
      onTap: level.isLocked
          ? null
          : () async {
              if (level.id == 'number_sequence') {
                await Future.delayed(const Duration(milliseconds: 50));
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NumberSequenceScreen(),
                  ),
                ).then((_) {
                  _loadCompletedLevels();
                });
              } else if (level.questionType == QuestionType.decompose) {
                await Future.delayed(const Duration(milliseconds: 50));
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DecomposeNumberScreen(level: level),
                  ),
                ).then((_) {
                  _loadCompletedLevels();
                });
              } else if (level.questionType == QuestionType.counting ||
                         level.questionType == QuestionType.missingNumber ||
                         level.questionType == QuestionType.matching ||
                         level.questionType == QuestionType.comparing) {
                await Future.delayed(const Duration(milliseconds: 50));
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuantityQuizScreen(level: level),
                  ),
                ).then((_) {
                  _loadCompletedLevels();
                });
              } else {
                await Future.delayed(const Duration(milliseconds: 50));
                if (!mounted) return;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizScreen(level: level),
                  ),
                ).then((_) {
                  _loadCompletedLevels();
                });
              }
            },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // ✅ Tính size dựa trên kích thước card thực tế
            final cardSize = constraints.maxWidth;
            final logoSize = cardSize * 0.45;   // 45% chiều rộng card
            final fontSize = cardSize * 0.1;    // 10% chiều rộng card
            final checkSize = cardSize * 0.08;  // 8% cho checkbox

            return Stack(
              children: [
                Positioned(
                  top: cardSize * 0.05,
                  left: cardSize * 0.05,
                  child: Container(
                    width: checkSize.clamp(20.0, 32.0),
                    height: checkSize.clamp(20.0, 32.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[400]!, width: 2),
                      borderRadius: BorderRadius.circular(6),
                      color: completedLevels.contains(level.id)
                          ? Colors.green[400]
                          : Colors.white,
                    ),
                    child: completedLevels.contains(level.id)
                        ? Icon(Icons.check,
                            size: checkSize.clamp(14.0, 22.0),
                            color: Colors.white)
                        : null,
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: logoSize,
                        height: logoSize,
                        child: Image.asset(
                          'assets/images/meow.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Text(
                              level.icon,
                              style: TextStyle(fontSize: logoSize * 0.7),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: cardSize * 0.04),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: cardSize * 0.06),
                        child: Text(
                          level.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: fontSize.clamp(11.0, 20.0),
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (level.isLocked)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Icon(
                      Icons.lock,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );
          },
        ),
      ),
    );
  }
}
