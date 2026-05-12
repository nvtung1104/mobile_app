import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: LeaderboardScreenContent());
  }
}

class LeaderboardScreenContent extends StatefulWidget {
  const LeaderboardScreenContent({super.key});

  @override
  State<LeaderboardScreenContent> createState() =>
      _LeaderboardScreenContentState();
}

class _LeaderboardScreenContentState extends State<LeaderboardScreenContent> {
  final List<Map<String, dynamic>> _players = [
    {'rank': 1, 'name': 'Tung NgVan', 'score': 400},
    {'rank': 2, 'name': 'Minh Tuấn',  'score': 350},
    {'rank': 3, 'name': 'Mai Linh',   'score': 330},
    {'rank': 4, 'name': 'Thu Hà',     'score': 290},
    {'rank': 5, 'name': 'Lan Anh',    'score': 270},
    {'rank': 6, 'name': 'Gia Huy',    'score': 240},
    {'rank': 7, 'name': 'Ngọc Mai',   'score': 210},
    {'rank': 8, 'name': 'Đức Anh',    'score': 190},
  ];

  final Map<String, dynamic> _currentUser = {
    'rank': 5, 'name': 'Bạn', 'score': 270,
  };

  String _getInitial(String name) {
    final parts = name.trim().split(' ');
    return parts.last.isNotEmpty ? parts.last[0].toUpperCase() : '?';
  }

  // ─── Colors ───────────────────────────────────────────────────────────────

  static const _bgColors = {
    1: [Color(0xFFFFF9C4), Color(0xFFFFECB3)],
    2: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)],
    3: [Color(0xFFFFE0CC), Color(0xFFFFCCB0)],
  };
  static const _avatarColors = {
    1: [Color(0xFFFFB300), Color(0xFFFF8F00)],
    2: [Color(0xFF9E9E9E), Color(0xFF757575)],
    3: [Color(0xFFBF8040), Color(0xFF8D5524)],
  };
  static const _borderColors = {
    1: Color(0xFFFFD700),
    2: Color(0xFFBDBDBD),
    3: Color(0xFFCD7F32),
  };
  static const _medals = {1: '🥇', 2: '🥈', 3: '🥉'};

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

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
            _buildHeader(isLandscape),
            Expanded(
              child: isLandscape
                  ? _buildLandscapeLayout()
                  : _buildPortraitLayout(),
            ),
            _buildCurrentUserFooter(),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader(bool isLandscape) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, isLandscape ? 6 : 16, 20, 8),
      child: Row(
        children: [
          const Text('🏆', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Text('Bảng Xếp Hạng',
              style: TextStyle(
                fontSize: isLandscape ? 16 : 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              )),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [Colors.pink[400]!, Colors.orange[400]!]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('Top ${_players.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PORTRAIT LAYOUT
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildPortraitLayout() {
    return Column(
      children: [
        _buildPortraitPodium(),
        const SizedBox(height: 8),
        Expanded(child: _buildList()),
      ],
    );
  }

  Widget _buildPortraitPodium() {
    if (_players.length < 3) return const SizedBox();
    final w = MediaQuery.of(context).size.width;

    // Tính kích thước dựa trên chiều rộng màn hình
    final avatarLg = w * 0.16;  // hạng 1
    final avatarSm = w * 0.13;  // hạng 2/3
    final fontLg   = w * 0.038;
    final fontSm   = w * 0.030;
    final scoreLg  = w * 0.042;
    final scoreSm  = w * 0.034;
    final medalLg  = w * 0.050;
    final medalSm  = w * 0.042;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Hạng 2
          Expanded(
            flex: 3,
            child: _buildPortraitCard(
              _players[1], 2,
              avatarSize: avatarSm, nameFontSize: fontSm,
              scoreFontSize: scoreSm, medalFontSize: medalSm,
            ),
          ),
          const SizedBox(width: 8),
          // Hạng 1 — to hơn, cao hơn
          Expanded(
            flex: 4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('👑', style: TextStyle(fontSize: w * 0.07)),
                _buildPortraitCard(
                  _players[0], 1,
                  avatarSize: avatarLg, nameFontSize: fontLg,
                  scoreFontSize: scoreLg, medalFontSize: medalLg,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Hạng 3
          Expanded(
            flex: 3,
            child: _buildPortraitCard(
              _players[2], 3,
              avatarSize: avatarSm, nameFontSize: fontSm,
              scoreFontSize: scoreSm, medalFontSize: medalSm,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitCard(
    Map<String, dynamic> player, int rank, {
    required double avatarSize,
    required double nameFontSize,
    required double scoreFontSize,
    required double medalFontSize,
  }) {
    final w = MediaQuery.of(context).size.width;
    final pad = w * 0.025;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: pad * 0.6, vertical: pad),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _bgColors[rank]!,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColors[rank]!, width: 2),
        boxShadow: [
          BoxShadow(
            color: _borderColors[rank]!.withValues(alpha: 0.3),
            blurRadius: 8, offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Container(
            width: avatarSize, height: avatarSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: _avatarColors[rank]!,
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(_getInitial(player['name']),
                  style: TextStyle(
                      fontSize: avatarSize * 0.42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
          SizedBox(height: pad * 0.5),
          Text(_medals[rank]!, style: TextStyle(fontSize: medalFontSize)),
          SizedBox(height: pad * 0.3),
          Text(player['name'],
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: nameFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
          SizedBox(height: pad * 0.4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('⭐', style: TextStyle(fontSize: scoreFontSize)),
              const SizedBox(width: 2),
              Text('${player['score']}',
                  style: TextStyle(
                      fontSize: scoreFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber[700])),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // LANDSCAPE LAYOUT
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildLandscapeLayout() {
    return Row(
      children: [
        // Podium chiếm 35% chiều rộng
        Expanded(flex: 35, child: _buildLandscapePodium()),
        const SizedBox(width: 8),
        // List chiếm 65%
        Expanded(flex: 65, child: _buildList()),
      ],
    );
  }

  Widget _buildLandscapePodium() {
    if (_players.length < 3) return const SizedBox();
    final h = MediaQuery.of(context).size.height;

    // ✅ Giảm thêm khi màn hình nhỏ (phone landscape h < 450)
    final scale = h < 450 ? 0.75 : 1.0;

    final avatarLg = h * 0.14 * scale;
    final avatarSm = h * 0.11 * scale;
    final fontLg   = h * 0.030 * scale;
    final fontSm   = h * 0.024 * scale;
    final scoreLg  = h * 0.034 * scale;
    final scoreSm  = h * 0.028 * scale;
    final medalLg  = h * 0.040 * scale;
    final medalSm  = h * 0.034 * scale;
    final crownSize = h * 0.055 * scale;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      child: SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Hạng 2
          Expanded(
            child: _buildLandscapeCard(
              _players[1], 2,
              avatarSize: avatarSm, nameFontSize: fontSm,
              scoreFontSize: scoreSm, medalFontSize: medalSm,
            ),
          ),
          const SizedBox(width: 6),
          // Hạng 1
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('👑', style: TextStyle(fontSize: crownSize)),
                _buildLandscapeCard(
                  _players[0], 1,
                  avatarSize: avatarLg, nameFontSize: fontLg,
                  scoreFontSize: scoreLg, medalFontSize: medalLg,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Hạng 3
          Expanded(
            child: _buildLandscapeCard(
              _players[2], 3,
              avatarSize: avatarSm, nameFontSize: fontSm,
              scoreFontSize: scoreSm, medalFontSize: medalSm,
            ),
          ),
        ],
      ),  // Row
      ),  // SingleChildScrollView
    );
  }

  Widget _buildLandscapeCard(
    Map<String, dynamic> player, int rank, {
    required double avatarSize,
    required double nameFontSize,
    required double scoreFontSize,
    required double medalFontSize,
  }) {
    final h = MediaQuery.of(context).size.height;
    final pad = h * 0.018;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: pad),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _bgColors[rank]!,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColors[rank]!, width: 2),
        boxShadow: [
          BoxShadow(
            color: _borderColors[rank]!.withValues(alpha: 0.3),
            blurRadius: 6, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: avatarSize, height: avatarSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: _avatarColors[rank]!,
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(_getInitial(player['name']),
                  style: TextStyle(
                      fontSize: avatarSize * 0.42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
          SizedBox(height: pad * 0.4),
          Text(_medals[rank]!, style: TextStyle(fontSize: medalFontSize)),
          SizedBox(height: pad * 0.3),
          Text(player['name'],
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: nameFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
          SizedBox(height: pad * 0.3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('⭐', style: TextStyle(fontSize: scoreFontSize)),
              const SizedBox(width: 2),
              Text('${player['score']}',
                  style: TextStyle(
                      fontSize: scoreFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber[700])),
            ],
          ),
        ],
      ),
    );
  }

  // ─── List từ hạng 4 trở đi ────────────────────────────────────────────────

  Widget _buildList() {
    final rest = _players.skip(3).toList();
    if (rest.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemCount: rest.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, indent: 60, color: Colors.grey[100]),
        itemBuilder: (context, index) {
          final player = rest[index];
          final isMe = player['name'] == _currentUser['name'];
          return _buildListItem(player, isMe);
        },
      ),
    );
  }

  Widget _buildListItem(Map<String, dynamic> player, bool isMe) {
    return Container(
      color: isMe ? Colors.blue[50] : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('${player['rank']}',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600])),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isMe ? Colors.blue[200] : Colors.teal[100],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(_getInitial(player['name']),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isMe ? Colors.blue[800] : Colors.teal[800])),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(player['name'],
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
                    color: isMe ? Colors.blue[700] : Colors.grey[800])),
          ),
          Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text('${player['score']}',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber[700])),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Current user footer ──────────────────────────────────────────────────

  Widget _buildCurrentUserFooter() {
    final isInTop = _players.any((p) => p['name'] == _currentUser['name']);
    if (isInTop) return const SizedBox(height: 8);

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.blue[400]!, Colors.purple[400]!]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(_getInitial(_currentUser['name']),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_currentUser['name'],
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text('Hạng #${_currentUser['rank']}',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8))),
              ],
            ),
          ),
          Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text('${_currentUser['score']}',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
