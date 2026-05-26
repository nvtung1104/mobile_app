import 'package:flutter/material.dart';
import 'level_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';
import 'courses_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _hideBottomNav = false;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkTokenValidity();
    }
  }

  Future<void> _checkTokenValidity() async {
    final isValid = await AuthService.verifyToken();
    if (!isValid && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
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
          const LevelScreenContent(
            onScrollChanged: (isScrollingDown) {
              if (_currentIndex == 0) {
                setState(() => _hideBottomNav = isScrollingDown);
              }
            },
          ),
          const HistoryScreenContent(),
          const LeaderboardScreenContent(),
          const CoursesScreen(),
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
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(
                    icon: Icons.home_rounded,
                    isSelected: _currentIndex == 0,
                    onTap: () => _onTabTap(0),
                  ),
                  _buildNavItem(
                    icon: Icons.history_rounded,
                    isSelected: _currentIndex == 1,
                    onTap: () => _onTabTap(1),
                  ),
                  _buildNavItem(
                    icon: Icons.leaderboard_rounded,
                    isSelected: _currentIndex == 2,
                    onTap: () => _onTabTap(2),
                  ),
                  _buildNavItem(
                    icon: Icons.menu_book_rounded,
                    isSelected: _currentIndex == 3,
                    onTap: () => _onTabTap(3),
                  ),
                  _buildNavItem(
                    icon: Icons.settings_rounded,
                    isSelected: _currentIndex == 4,
                    onTap: () => _onTabTap(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[700] : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.blue.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Center(
          child: AnimatedScale(
            scale: isSelected ? 1.1 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[600],
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
