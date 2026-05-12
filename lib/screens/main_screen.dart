import 'package:flutter/material.dart';
import 'level_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _hideBottomNav = false;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTap(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
      if (index != 0) _hideBottomNav = false;
    });
    // jumpToPage: chuyển tức thì, không animation, không frame trung gian
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.purple[100], // ✅ Match màu top của gradient các tab
      body: PageView(
        controller: _pageController,
        // Tắt swipe để chỉ chuyển tab bằng bottom nav
        physics: const NeverScrollableScrollPhysics(),
        // Giữ state tất cả tabs
        children: [
          LevelScreenContent(
            onScrollChanged: (isScrollingDown) {
              if (_currentIndex == 0) {
                setState(() => _hideBottomNav = isScrollingDown);
              }
            },
          ),
          const HistoryScreenContent(),
          const LeaderboardScreenContent(),
          const SettingsScreenContent(),
        ],
      ),
      bottomNavigationBar: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: SizedBox(
          height: (isLandscape && _hideBottomNav) ? 0 : null,
          child: ClipRect(
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              offset: (isLandscape && _hideBottomNav)
                  ? const Offset(0, 1)
                  : Offset.zero,
              child: _buildBottomNavigationBar(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.95), Colors.white],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: isLandscape ? 4 : 10,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: _currentIndex == 0,
                isLandscape: isLandscape,
                onTap: () => _onTabTap(0),
              ),
              _buildNavItem(
                icon: Icons.history_rounded,
                label: 'History',
                isSelected: _currentIndex == 1,
                isLandscape: isLandscape,
                onTap: () => _onTabTap(1),
              ),
              _buildNavItem(
                icon: Icons.leaderboard_rounded,
                label: 'Ranking',
                isSelected: _currentIndex == 2,
                isLandscape: isLandscape,
                onTap: () => _onTabTap(2),
              ),
              _buildNavItem(
                icon: Icons.settings_rounded,
                label: 'Settings',
                isSelected: _currentIndex == 3,
                isLandscape: isLandscape,
                onTap: () => _onTabTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required bool isLandscape,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 12 : 20,
          vertical: isLandscape ? 4 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: Icon(
                icon,
                color: isSelected ? Colors.blue[600] : Colors.grey[600],
                size: isLandscape ? 24 : 28,
              ),
            ),
            SizedBox(height: isLandscape ? 2 : 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              style: TextStyle(
                fontSize: isLandscape ? 10 : 12,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.blue[600] : Colors.grey[600],
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
