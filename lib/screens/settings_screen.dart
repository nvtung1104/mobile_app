import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/settings_service.dart';
import '../services/audio_service.dart';
import 'login_screen.dart';

// ✅ Wrapper dùng trong LevelScreen standalone
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SettingsScreenContent());
  }
}

// ✅ Content dùng trong MainScreen bottom nav
class SettingsScreenContent extends StatefulWidget {
  const SettingsScreenContent({super.key});

  @override
  State<SettingsScreenContent> createState() => _SettingsScreenContentState();
}

class _SettingsScreenContentState extends State<SettingsScreenContent> {
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _isLoadingSettings = true;

  // User info (từ token đã lưu)
  String _userName = 'Người dùng';
  String _userEmail = '';
  String? _userAvatar;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    bool sound = true;
    bool music = true;
    Map<String, dynamic>? user;

    try {
      // Timeout 3s để tránh treo mãi
      final results = await Future.wait([
        SettingsService.getSoundEnabled(),
        SettingsService.getMusicEnabled(),
        AuthService.getUser(),
      ]).timeout(const Duration(seconds: 3));

      sound = results[0] as bool;
      music = results[1] as bool;
      user = results[2] as Map<String, dynamic>?;
    } catch (_) {
      // Nếu lỗi hoặc timeout → dùng giá trị mặc định
    }

    if (!mounted) return;
    setState(() {
      _soundEnabled = sound;
      _musicEnabled = music;
      _isLoadingSettings = false;
      if (user != null) {
        _userName = user['name'] ?? user['username'] ?? 'Người dùng';
        _userEmail = user['email'] ?? '';
        _userAvatar = user['avatar'];
      }
    });
  }

  // ─── Handlers ───────────────────────────────────────────────────────────────

  Future<void> _toggleSound(bool value) async {
    setState(() => _soundEnabled = value);
    await SettingsService.setSoundEnabled(value);
    AudioService.soundEnabled = value; // ✅ Cập nhật static flag ngay lập tức
    
    // Nếu tắt âm thanh thì dừng TTS đang chạy
    if (!value) {
      final audio = AudioService();
      await audio.stop();
    }
  }

  Future<void> _toggleMusic(bool value) async {
    setState(() => _musicEnabled = value);
    await SettingsService.setMusicEnabled(value);
    // TODO: Dừng/bật nhạc nền khi có music service
  }

  void _showChangePasswordDialog() {
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.purple[400], size: 22),
              const SizedBox(width: 8),
              const Text('Đổi mật khẩu', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogTextField(
                  controller: oldPassCtrl,
                  label: 'Mật khẩu hiện tại',
                  obscure: obscureOld,
                  onToggle: () => setDialogState(() => obscureOld = !obscureOld),
                ),
                const SizedBox(height: 12),
                _dialogTextField(
                  controller: newPassCtrl,
                  label: 'Mật khẩu mới',
                  obscure: obscureNew,
                  onToggle: () => setDialogState(() => obscureNew = !obscureNew),
                ),
                const SizedBox(height: 12),
                _dialogTextField(
                  controller: confirmPassCtrl,
                  label: 'Xác nhận mật khẩu mới',
                  obscure: obscureConfirm,
                  onToggle: () =>
                      setDialogState(() => obscureConfirm = !obscureConfirm),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (newPassCtrl.text != confirmPassCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snackBar('Mật khẩu xác nhận không khớp', isError: true),
                        );
                        return;
                      }
                      if (newPassCtrl.text.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snackBar('Mật khẩu mới ít nhất 6 ký tự', isError: true),
                        );
                        return;
                      }
                      setDialogState(() => isLoading = true);
                      final result = await AuthService.changePassword(
                        currentPassword: oldPassCtrl.text,
                        newPassword: newPassCtrl.text,
                        newPasswordConfirmation: confirmPassCtrl.text,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snackBar(result.message, isError: !result.isSuccess),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red[400], size: 22),
            const SizedBox(width: 8),
            const Text('Đăng xuất', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              // Capture navigator BEFORE any await to avoid context-after-async-gap
              final navigator = Navigator.of(context);
              Navigator.pop(ctx);
              try {
                await AuthService.logout();
              } catch (_) {}
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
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
        child: _isLoadingSettings
            ? const Center(child: CircularProgressIndicator())
            : isLandscape
                ? _buildLandscapeLayout(size)
                : _buildPortraitLayout(size),
      ),
    );
  }

  Widget _buildPortraitLayout(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildProfileCard(),
          const SizedBox(height: 20),
          _buildSectionTitle('Âm thanh'),
          const SizedBox(height: 10),
          _buildSoundCard(),
          const SizedBox(height: 20),
          _buildSectionTitle('Tài khoản'),
          const SizedBox(height: 10),
          _buildAccountCard(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildProfileCard(),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Âm thanh'),
                const SizedBox(height: 10),
                _buildSoundCard(),
                const SizedBox(height: 16),
                _buildSectionTitle('Tài khoản'),
                const SizedBox(height: 10),
                _buildAccountCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Text(
      'Cài đặt',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }

  // ─── Profile Card ────────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Stack(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.purple[300]!, Colors.blue[300]!],
                  ),
                ),
                child: _userAvatar != null
                    ? ClipOval(
                        child: Image.network(
                          _userAvatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _defaultAvatar(),
                        ),
                      )
                    : _defaultAvatar(),
              ),
              // Edit badge
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    // TODO: Chọn ảnh từ gallery khi có API
                    ScaffoldMessenger.of(context).showSnackBar(
                      _snackBar('Tính năng đổi avatar sẽ có sớm'),
                    );
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.purple[400],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.edit, size: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                if (_userEmail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _userEmail,
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],
                const SizedBox(height: 8),
                // Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '🐱 Little Cat Member',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.purple[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    return Center(
      child: Text(
        _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // ─── Sound Card ──────────────────────────────────────────────────────────────

  Widget _buildSoundCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSwitchTile(
            icon: Icons.volume_up_rounded,
            iconColor: Colors.orange[400]!,
            title: 'Âm thanh',
            subtitle: 'Tiếng khi trả lời đúng/sai',
            value: _soundEnabled,
            onChanged: _toggleSound,
            isFirst: true,
          ),
          Divider(height: 1, indent: 56, color: Colors.grey[100]),
          _buildSwitchTile(
            icon: Icons.music_note_rounded,
            iconColor: Colors.green[400]!,
            title: 'Nhạc nền',
            subtitle: 'Nhạc chạy trong khi học',
            value: _musicEnabled,
            onChanged: _toggleMusic,
            isLast: true,
          ),
        ],
      ),
    );
  }

  // ─── Account Card ────────────────────────────────────────────────────────────

  Widget _buildAccountCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildActionTile(
            icon: Icons.lock_outline_rounded,
            iconColor: Colors.blue[400]!,
            title: 'Đổi mật khẩu',
            subtitle: 'Cập nhật mật khẩu của bạn',
            onTap: _showChangePasswordDialog,
            isFirst: true,
          ),
          Divider(height: 1, indent: 56, color: Colors.grey[100]),
          _buildActionTile(
            icon: Icons.logout_rounded,
            iconColor: Colors.red[400]!,
            title: 'Đăng xuất',
            subtitle: 'Thoát khỏi tài khoản',
            onTap: _showLogoutDialog,
            titleColor: Colors.red[400],
            isLast: true,
          ),
        ],
      ),
    );
  }

  // ─── Reusable Tiles ──────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.grey[600],
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(20) : Radius.zero,
        bottom: isLast ? const Radius.circular(20) : Radius.zero,
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.purple[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(20) : Radius.zero,
        bottom: isLast ? const Radius.circular(20) : Radius.zero,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: titleColor ?? Colors.grey[800],
                        ),
                      ),
                      Text(
                        subtitle,
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  Widget _dialogTextField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: Colors.grey[800], fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 13),
        prefixIcon:
            Icon(Icons.lock_outline, color: Colors.purple[300], size: 18),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey[400],
            size: 18,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.purple[400]!, width: 2),
        ),
      ),
    );
  }

  SnackBar _snackBar(String message, {bool isError = false}) {
    return SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: isError ? Colors.red[400] : Colors.green[400],
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }
}
