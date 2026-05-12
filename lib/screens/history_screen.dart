import 'package:flutter/material.dart';
import '../models/history_record.dart';
import '../services/history_service.dart';
import '../utils/screen_utils.dart';

// ✅ Main widget with bottom navigation (kept for backward compatibility)
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: HistoryScreenContent(),
    );
  }
}

// ✅ Content only (used in MainScreen)
class HistoryScreenContent extends StatefulWidget {
  const HistoryScreenContent({super.key});

  @override
  State<HistoryScreenContent> createState() => _HistoryScreenContentState();
}

class _HistoryScreenContentState extends State<HistoryScreenContent> {
  final HistoryService _historyService = HistoryService();
  List<HistoryRecord> _history = [];
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });

    final history = await _historyService.getHistory();
    final stats = await _historyService.getStatistics();

    setState(() {
      _history = history;
      _statistics = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.purple[100]!, Colors.blue[50]!],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header (without back button)
            Padding(
              padding: EdgeInsets.all(screen.padding),
              child: Text(
                'Lịch sử làm bài',
                style: TextStyle(
                  fontSize: screen.titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),

            // Statistics Card
            if (!_isLoading && _history.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screen.padding),
                child: Container(
                  padding: EdgeInsets.all(screen.padding * 1.5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[400]!, Colors.purple[400]!],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        '${_statistics['totalAttempts']}',
                        'Lần làm',
                        Icons.quiz,
                        screen,
                      ),
                      _buildStatItem(
                        '${_statistics['averageScore']}%',
                        'Điểm TB',
                        Icons.trending_up,
                        screen,
                      ),
                      _buildStatItem(
                        '${_statistics['perfectScores']}',
                        'Hoàn hảo',
                        Icons.emoji_events,
                        screen,
                      ),
                    ],
                  ),
                ),
              ),

            SizedBox(height: screen.padding),

            // History List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _history.isEmpty
                      ? _buildEmptyState(screen)
                      : ListView.builder(
                          padding: EdgeInsets.all(screen.padding),
                          itemCount: _history.length,
                          itemBuilder: (context, index) {
                            return _buildHistoryCard(_history[index], screen);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String value, String label, IconData icon, ScreenUtils screen) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: screen.iconSize),
        SizedBox(height: screen.padding * 0.3),
        Text(
          value,
          style: TextStyle(
            fontSize: screen.titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: screen.bodyFontSize * 0.8,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(HistoryRecord record, ScreenUtils screen) {
    Color cardColor;
    switch (record.colorName) {
      case 'gold':
        cardColor = Colors.amber[100]!;
        break;
      case 'green':
        cardColor = Colors.green[100]!;
        break;
      case 'blue':
        cardColor = Colors.blue[100]!;
        break;
      default:
        cardColor = Colors.orange[100]!;
    }

    return Container(
      margin: EdgeInsets.only(bottom: screen.padding),
      padding: EdgeInsets.all(screen.padding * 1.2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: cardColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Emoji
          Container(
            width: screen.iconSize * 2,
            height: screen.iconSize * 2,
            decoration: BoxDecoration(
              color: cardColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                record.emoji,
                style: TextStyle(fontSize: screen.iconSize * 1.2),
              ),
            ),
          ),
          SizedBox(width: screen.padding),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.levelTitle,
                  style: TextStyle(
                    fontSize: screen.bodyFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: screen.padding * 0.3),
                Text(
                  record.formattedDate,
                  style: TextStyle(
                    fontSize: screen.bodyFontSize * 0.85,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Score
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screen.padding,
              vertical: screen.padding * 0.5,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '${record.score}/${record.totalQuestions}',
                  style: TextStyle(
                    fontSize: screen.bodyFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  '${record.percentage}%',
                  style: TextStyle(
                    fontSize: screen.bodyFontSize * 0.8,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ScreenUtils screen) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '📚',
            style: TextStyle(fontSize: screen.iconSize * 3),
          ),
          SizedBox(height: screen.padding),
          Text(
            'Chưa có lịch sử',
            style: TextStyle(
              fontSize: screen.titleFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: screen.padding * 0.5),
          Text(
            'Hoàn thành bài tập để xem lịch sử',
            style: TextStyle(
              fontSize: screen.bodyFontSize,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
