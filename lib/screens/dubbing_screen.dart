import 'package:flutter/material.dart';
import '../services/permission_service.dart';

class DubbingScreen extends StatefulWidget {
  const DubbingScreen({super.key});

  @override
  State<DubbingScreen> createState() => _DubbingScreenState();
}

class _DubbingScreenState extends State<DubbingScreen> {
  bool _isChecking = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final has = await PermissionService.hasDubbingPermissions();
    if (!mounted) return;
    setState(() {
      _hasPermission = has;
      _isChecking = false;
    });
  }

  Future<void> _requestPermissions() async {
    setState(() => _isChecking = true);

    final result = await PermissionService.requestDubbingPermissions();
    if (!mounted) return;

    if (result == PermissionResult.granted) {
      setState(() {
        _hasPermission = true;
        _isChecking = false;
      });
    } else if (result == PermissionResult.permanentlyDenied) {
      setState(() => _isChecking = false);
      _showPermanentlyDeniedDialog();
    } else {
      setState(() => _isChecking = false);
    }
  }

  void _showPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('⚙️', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text('Cần cấp quyền', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Text(
          'Bạn đã từ chối quyền vĩnh viễn.\n'
          'Vui lòng vào Cài đặt → Ứng dụng → Little Cat → Quyền để bật Microphone và Camera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await PermissionService.openSettings();
              // Kiểm tra lại sau khi user quay về
              await Future.delayed(const Duration(milliseconds: 500));
              _checkPermissions();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Mở Cài đặt'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back, color: Colors.grey[700], size: 22),
          ),
        ),
      ),
      body: SafeArea(
        child: _isChecking
            ? const Center(child: CircularProgressIndicator())
            : _hasPermission
                ? _buildDubbingContent()
                : _buildPermissionRequest(),
      ),
    );
  }

  // ─── Màn hình xin quyền ──────────────────────────────────────────────────

  Widget _buildPermissionRequest() {
    final size = MediaQuery.of(context).size;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isLandscape ? 24 : 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: isLandscape ? 80 : 120,
              height: isLandscape ? 80 : 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[300]!, Colors.blue[300]!],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mic_rounded,
                size: isLandscape ? 40 : 60,
                color: Colors.white,
              ),
            ),
            SizedBox(height: isLandscape ? 16 : 28),

            // Title
            Text(
              'Lồng tiếng',
              style: TextStyle(
                fontSize: isLandscape ? 22 : 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: isLandscape ? 8 : 12),

            // Description
            Text(
              'Tính năng này cần quyền truy cập\nMicrophone và Camera để hoạt động.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isLandscape ? 13 : 15,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            SizedBox(height: isLandscape ? 20 : 32),

            // Permission items
            _buildPermissionItem(
              icon: Icons.mic_rounded,
              color: Colors.purple[400]!,
              title: 'Microphone',
              desc: 'Để ghi âm giọng nói lồng tiếng',
            ),
            const SizedBox(height: 12),
            _buildPermissionItem(
              icon: Icons.videocam_rounded,
              color: Colors.blue[400]!,
              title: 'Camera',
              desc: 'Để quay video khi lồng tiếng',
            ),
            SizedBox(height: isLandscape ? 24 : 36),

            // Button
            SizedBox(
              width: size.width * (isLandscape ? 0.4 : 0.7),
              height: 52,
              child: ElevatedButton(
                onPressed: _requestPermissions,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[400],
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Cấp quyền',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionItem({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                Text(desc,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey[400]),
        ],
      ),
    );
  }

  // ─── Màn hình chính sau khi có quyền ─────────────────────────────────────

  Widget _buildDubbingContent() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isLandscape ? 16 : 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: isLandscape ? 8 : 20),
          Text('🎙️', style: TextStyle(fontSize: isLandscape ? 50 : 80)),
          SizedBox(height: isLandscape ? 12 : 20),
          Text(
            'Lồng tiếng',
            style: TextStyle(
              fontSize: isLandscape ? 22 : 28,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: isLandscape ? 8 : 12),
          Text(
            'Tính năng đang được phát triển\nSẽ ra mắt sớm! 🚀',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isLandscape ? 13 : 16,
              color: Colors.grey[500],
              height: 1.5,
            ),
          ),
          SizedBox(height: isLandscape ? 16 : 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green[300]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green[600], size: 18),
                const SizedBox(width: 6),
                Text(
                  'Đã cấp quyền Mic & Camera',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isLandscape ? 8 : 0),
        ],
      ),
    );
  }
}
