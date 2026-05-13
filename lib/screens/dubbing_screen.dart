import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_min_gpl/return_code.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  KHÔNG cần thêm package nào — dùng MethodChannel để lưu video vào album
//
//  pubspec.yaml hiện tại đã đủ:
//    camera: ^0.10.5
//    permission_handler: ^11.3.1
//
//  Android — AndroidManifest.xml đã có đủ các permission cần thiết ✓
//    READ_EXTERNAL_STORAGE / WRITE_EXTERNAL_STORAGE (≤ API 32)
//    Cần thêm 1 dòng cho API 33+:
//      <uses-permission android:name="android.permission.READ_MEDIA_VIDEO"/>
//
//  iOS — Info.plist đã có đủ ✓
//    NSPhotoLibraryAddUsageDescription
//    NSCameraUsageDescription / NSMicrophoneUsageDescription
//
//  Native MethodChannel cần implement ở:
//    Android → android/app/src/main/kotlin/.../MainActivity.kt  (xem cuối file)
//    iOS     → ios/Runner/AppDelegate.swift                      (xem cuối file)
// ─────────────────────────────────────────────────────────────────────────────

/// Lưu video vào gallery dùng package gal
Future<bool> saveVideoToGallery(String filePath) async {
  try {
    await Gal.putVideo(filePath, album: 'Little Cat');
    return true;
  } catch (e) {
    debugPrint('saveVideoToGallery error: $e');
    return false;
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Màn hình chọn video để lồng tiếng
class DubbingScreen extends StatelessWidget {
  DubbingScreen({super.key});

  // Mock data video — thay bằng API thật sau
  final List<Map<String, String>> _videos = [
    {
      'title': 'The Big Green Forest',
      'subtitle': 'I Can Hop - Little Fox',
      'url': 'https://s3.vn-hcm-1.vietnix.cloud/littlecat/Stories/littlefox/L1/L1%20The%20Big%20Green%20Forest/The%20Big%20Green%20Forest%201%20I%20Can%20Hop%20Little%20Fox_no_vocals.mp4',
      'thumbnail': '🌲',
      'level': 'Level 1',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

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
        title: Text(
          'Lồng tiếng',
          style: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.bold,
            fontSize: isLandscape ? 16 : 20,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              'Chọn video để lồng tiếng',
              style: TextStyle(
                fontSize: isLandscape ? 14 : 16,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isLandscape ? 4 : 8,
              ),
              itemCount: _videos.length,
              itemBuilder: (context, index) {
                final video = _videos[index];
                return _buildVideoCard(context, video, isLandscape);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(BuildContext context, Map<String, String> video, bool isLandscape) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DubbingRecordingScreen(
              videoUrl: video['url']!,
              videoTitle: video['title']!,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: isLandscape ? 80 : 100,
              height: isLandscape ? 60 : 75,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[300]!, Colors.blue[300]!],
                ),
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(16)),
              ),
              child: Center(
                child: Text(
                  video['thumbnail']!,
                  style: TextStyle(fontSize: isLandscape ? 28 : 36),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.purple[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      video['level']!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.purple[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video['title']!,
                    style: TextStyle(
                      fontSize: isLandscape ? 13 : 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    video['subtitle']!,
                    style: TextStyle(
                      fontSize: isLandscape ? 11 : 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            // Start button
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink[300]!, Colors.orange[300]!],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mic_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Màn hình lồng tiếng
/// - Phone  : chia đôi dọc (video trên | camera dưới)
/// - Tablet : video full, camera thu nhỏ hình tròn góc dưới phải
class DubbingRecordingScreen extends StatefulWidget {
  final String videoUrl;
  final String videoTitle;

  const DubbingRecordingScreen({
    super.key,
    required this.videoUrl,
    required this.videoTitle,
  });

  @override
  State<DubbingRecordingScreen> createState() => _DubbingRecordingScreenState();
}

class _DubbingRecordingScreenState extends State<DubbingRecordingScreen> {
  // ── Camera ────────────────────────────────────────────────────────────────
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _isCameraOn = true;

  // ── Video Player ──────────────────────────────────────────────────────────
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  String? _localVideoPath; // ✅ Path video đã download về local

  // ── Paths ─────────────────────────────────────────────────────────────────
  String? _cameraPath; // path video camera tạm

  // ── Timer ─────────────────────────────────────────────────────────────────
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRecording = false;

  // ── Saving overlay ────────────────────────────────────────────────────────
  bool _isSaving = false;

  // ── Device ────────────────────────────────────────────────────────────────
  bool get _isTablet {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final shortest = view.physicalSize.shortestSide / view.devicePixelRatio;
    return shortest >= 600;
  }

  String get _timerLabel {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _initCamera();
    _initVideo();
    _downloadSourceVideo(); // ✅ Download ngay khi mở màn hình
  }

  // ✅ Download video gốc về local — stream từng chunk, không load vào RAM
  Future<void> _downloadSourceVideo() async {
    try {
      final tmpDir = await getTemporaryDirectory();
      _localVideoPath = '${tmpDir.path}/source_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final httpClient = HttpClient();
      final request = await httpClient.getUrl(Uri.parse(widget.videoUrl));
      final response = await request.close();
      // ✅ Stream từng chunk ra file, không giữ toàn bộ trong RAM
      final sink = File(_localVideoPath!).openWrite();
      await response.pipe(sink);
      await sink.close();
      httpClient.close();
      debugPrint('✅ Source video downloaded: $_localVideoPath (${File(_localVideoPath!).lengthSync()} bytes)');
    } catch (e) {
      debugPrint('❌ Download failed: $e');
      _localVideoPath = null;
    }
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    );
    try {
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      if (!mounted) return;
      setState(() => _videoReady = true);
    } catch (e) {
      debugPrint('Video init error: $e');
    }
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _cameraController = CameraController(
      front,
      ResolutionPreset.medium, // ✅ medium thay vì high — tiết kiệm RAM
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg, // ✅ ít RAM hơn yuv420
    );
    try {
      await _cameraController!.initialize();
      if (!mounted) return;
      setState(() => _cameraReady = true);
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable(); // ✅ Đảm bảo tắt khi rời màn hình
    _cameraController?.dispose();
    _videoController?.dispose();
    // Xóa file video đã download
    if (_localVideoPath != null) {
      try { File(_localVideoPath!).deleteSync(); } catch (_) {}
    }
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  Album permission
  // ══════════════════════════════════════════════════════════════════════════

  Future<bool> _ensurePhotosPermission() async {
    // ✅ Dùng gal để check và xin quyền
    final hasAccess = await Gal.hasAccess(toAlbum: true);
    if (hasAccess) return true;

    final granted = await Gal.requestAccess(toAlbum: true);
    if (!granted) {
      await _showPermissionDeniedDialog();
    }
    return granted;
  }

  Future<void> _showPermissionDeniedDialog() async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('📷', style: TextStyle(fontSize: 22)),
            SizedBox(width: 8),
            Text('Cần quyền truy cập Album',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Bạn đã từ chối quyền vĩnh viễn.\n\n'
          'Vui lòng vào:\nCài đặt → Ứng dụng → Little Cat → Quyền\n'
          'và bật "Thư viện ảnh" hoặc "Bộ nhớ" để lưu video lồng tiếng.',
          style: TextStyle(height: 1.55, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await openAppSettings();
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

  // ══════════════════════════════════════════════════════════════════════════
  //  Recording flow
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> _startRecording() async {
    // Xin quyền album trước
    final hasAlbum = await _ensurePhotosPermission();
    if (!hasAlbum) {
      _showSnackBar('⚠️  Cần quyền album để lưu video.', isError: true);
      return;
    }

    // ── Ghi camera với audio (enableAudio: true đã set trong initCamera) ──
    if (_cameraReady && _cameraController != null) {
      try {
        await _cameraController!.startVideoRecording();
        debugPrint('📹 Camera recording started with audio');
      } catch (e) {
        _showSnackBar('Lỗi bắt đầu quay: $e', isError: true);
        return;
      }
    }

    setState(() => _isRecording = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
    _videoController?.play();
    // ✅ Giữ màn hình sáng, ngăn Android kill app khi đang ghi
    WakelockPlus.enable();
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    _videoController?.pause();
    WakelockPlus.disable(); // ✅ Tắt wakelock khi dừng ghi
    
    // ✅ Lưu trạng thái camera lúc dừng
    final wasCameraOn = _isCameraOn;

    final confirmed = await _showStopConfirmDialog();
    if (confirmed != true) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _elapsedSeconds++);
      });
      _videoController?.play();
      return;
    }

    setState(() => _isSaving = true);

    try {
      // ── Dừng camera → lấy video có audio từ mic ───────────────────────────
      XFile? cameraFile;
      if (_cameraReady && _cameraController != null) {
        cameraFile = await _cameraController!.stopVideoRecording();
        _cameraPath = cameraFile.path;
        debugPrint('📹 Camera stopped: $_cameraPath (${File(_cameraPath!).lengthSync()} bytes)');
      }

      if (_cameraPath == null) {
        _showSnackBar('❌  Không có video camera.', isError: true);
        return;
      }

      final tmpDir = await getTemporaryDirectory();
      final outputPath = '${tmpDir.path}/dubbing_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final cameraDuration = _elapsedSeconds;

      // ── Kiểm tra video gốc đã download ────────────────────────────────
      if (_localVideoPath == null || !File(_localVideoPath!).existsSync() || File(_localVideoPath!).lengthSync() < 1000) {
        _showSnackBar('❌  Video gốc chưa tải xong, thử lại.', isError: true);
        return;
      }
      debugPrint('✅ Source video: $_localVideoPath (${File(_localVideoPath!).lengthSync()} bytes)');

      // ── Tạo ảnh logo tạm để dùng khi camera tắt ──────────────────────
      String? logoImagePath;
      if (!wasCameraOn) {
        // Copy app_logo.png ra temp để ffmpeg dùng
        final logoBytes = await _loadAssetBytes('assets/images/meow.png');
        if (logoBytes != null) {
          logoImagePath = '${tmpDir.path}/pip_logo.png';
          await File(logoImagePath).writeAsBytes(logoBytes);
        }
      }

      // ── FFmpeg compose ────────────────────────────────────────────────
      String ffmpegCmd;

      if (wasCameraOn) {
        // Camera BẬT: PiP là camera video thật
        ffmpegCmd =
            '-y '
            '-i "$_localVideoPath" '
            '-i "$_cameraPath" '
            '-filter_complex '
            '[0:v]scale=1280:720[bg];'
            '[1:v]scale=240:180[cam];'
            '[bg][cam]overlay=W-w-20:H-h-20[v];'
            '[0:a]volume=0.3[bgm];'
            '[1:a]volume=1.5[voice];'
            '[bgm][voice]amix=inputs=2:duration=first[a] '
            '-map [v] -map [a] '
            '-c:v libx264 -preset ultrafast -c:a aac -b:a 128k '
            '-t $cameraDuration '
            '"$outputPath"';
      } else if (logoImagePath != null) {
        // Camera TẮT: PiP là logo con mèo (ảnh tĩnh)
        ffmpegCmd =
            '-y '
            '-i "$_localVideoPath" '
            '-loop 1 -i "$logoImagePath" '  // ảnh tĩnh lặp lại
            '-i "$_cameraPath" '            // chỉ lấy audio mic
            '-filter_complex '
            '[0:v]scale=1280:720[bg];'
            '[1:v]scale=180:180[logo];'     // logo hình vuông
            '[bg][logo]overlay=W-w-20:H-h-20[v];'
            '[0:a]volume=0.3[bgm];'
            '[2:a]volume=1.5[voice];'
            '[bgm][voice]amix=inputs=2:duration=first[a] '
            '-map [v] -map [a] '
            '-c:v libx264 -preset ultrafast -c:a aac -b:a 128k '
            '-t $cameraDuration '
            '"$outputPath"';
      } else {
        // Camera TẮT, không có logo: chỉ video gốc + audio mic
        ffmpegCmd =
            '-y '
            '-i "$_localVideoPath" '
            '-i "$_cameraPath" '
            '-filter_complex '
            '[0:a]volume=0.3[bgm];'
            '[1:a]volume=1.5[voice];'
            '[bgm][voice]amix=inputs=2:duration=first[a] '
            '-map 0:v -map [a] '
            '-c:v copy -c:a aac -b:a 128k '
            '-t $cameraDuration '
            '"$outputPath"';
      }

      debugPrint('▶ FFmpeg (camera ${wasCameraOn ? "ON" : "OFF"}): $ffmpegCmd');
      final session = await FFmpegKit.execute(ffmpegCmd);
      final rc = await session.getReturnCode();
      debugPrint('FFmpeg return code: $rc');

      if (ReturnCode.isSuccess(rc)) {
        final saved = await saveVideoToGallery(outputPath);
        if (mounted) {
          _showSnackBar(
            saved ? '✅  Video lồng tiếng đã lưu vào album "Little Cat"!' : '❌  Không thể lưu video.',
            isError: !saved,
          );
        }
      } else {
        final logs = await session.getAllLogsAsString();
        debugPrint('FFmpeg failed: $logs');
        final shortLog = logs != null && logs.length > 300
            ? logs.substring(logs.length - 300)
            : (logs ?? 'unknown error');
        if (mounted) _showSnackBar('❌  FFmpeg lỗi: $shortLog', isError: true);
      }

      _cleanupTempFiles([_cameraPath, outputPath, _localVideoPath, logoImagePath]);
      _localVideoPath = null;
    } catch (e) {
      if (mounted) _showSnackBar('❌  Lỗi: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isRecording = false;
          _elapsedSeconds = 0;
          _cameraPath = null;
        });
        Navigator.pop(context);
      }
    }
  }

  // ✅ Load asset bytes để copy ra temp file
  Future<List<int>?> _loadAssetBytes(String assetPath) async {
    try {
      final data = await DefaultAssetBundle.of(context).load(assetPath);
      return data.buffer.asUint8List();
    } catch (e) {
      debugPrint('Load asset error: $e');
      return null;
    }
  }

  void _cleanupTempFiles(List<String?> paths) {
    for (final p in paths) {
      if (p != null) {
        try { File(p).deleteSync(); } catch (_) {}
      }
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[700] : Colors.green[700],
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Stop confirm dialog ───────────────────────────────────────────────────

  Future<bool?> _showStopConfirmDialog() {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'confirm',
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, anim, _) => Align(
        alignment: Alignment.center,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                      color: Colors.green[50], shape: BoxShape.circle),
                  child: const Center(
                      child: Text('💾', style: TextStyle(fontSize: 28))),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Dừng và lưu video?',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Video lồng tiếng sẽ được lưu\nvào album "Little Cat" trên thiết bị.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14, color: Colors.grey[600], height: 1.55),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('Tiếp tục',
                            style: TextStyle(color: Colors.black87)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[600],
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save_alt_rounded,
                                color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text('Lưu video',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ],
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
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.88, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
          child: child,
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  Build
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isRecording,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && _isRecording) {
          await _stopRecording();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              _isTablet ? _buildTabletLayout() : _buildPhoneLayout(),
              if (_isSaving) _buildSavingOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(strokeWidth: 3)),
              const SizedBox(height: 16),
              const Text('Đang lưu video...',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('Vui lòng đợi',
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  Layouts
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildPhoneLayout() {
    return Column(
      children: [
        // ✅ Video fill hết nửa trên, không letterbox
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildVideoPlayer(),
              // Nút quay lại chỉ hiện khi KHÔNG recording
              if (!_isRecording)
                Positioned(
                  top: 8,
                  left: 8,
                  child: _buildBackButton(),
                ),
              // Recording bar (có nút back bên trong) khi đang recording
              if (_isRecording)
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: _buildRecordingBar(),
                ),
              if (!_isRecording) _buildStartButton(),
            ],
          ),
        ),
        Container(height: 2, color: Colors.white24),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildCameraPreview(radius: 0),
              Positioned(
                  bottom: 8,
                  right: 8,
                  child: _buildCameraToggleBtn()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Stack(
      children: [
        Positioned.fill(child: _buildVideoPlayer()),
        // ✅ Nút quay lại góc trên trái
        Positioned(
          top: 8,
          left: 8,
          child: _buildBackButton(),
        ),
        if (_isRecording)
          Positioned(
              top: 0, left: 0, right: 0, child: _buildRecordingBar()),
        if (!_isRecording) Center(child: _buildStartButton()),
        Positioned(
          bottom: 24,
          right: 20,
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  color: Colors.black,
                ),
                clipBehavior: Clip.hardEdge,
                child: _buildCameraPreview(radius: 60),
              ),
              const SizedBox(height: 6),
              _buildCameraToggleBtn(),
            ],
          ),
        ),
        Positioned(bottom: 70, right: 156, child: _buildLiveButton()),
      ],
    );
  }

  // ✅ Nút quay lại
  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () {
        if (_isRecording) {
          _stopRecording();
        } else {
          Navigator.pop(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  Shared widgets
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildVideoPlayer() {
    if (_videoReady && _videoController != null) {
      // ✅ Fill hết không gian, crop nếu cần (giống cover)
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _videoController!.value.size.width,
          height: _videoController!.value.size.height,
          child: VideoPlayer(_videoController!),
        ),
      );
    }
    // Loading placeholder
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Colors.white70),
            const SizedBox(height: 12),
            Text(
              'Đang tải video...',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview({double radius = 0}) {
    if (_cameraReady && _cameraController != null && _isCameraOn) {
      return ClipRRect(
        borderRadius: radius > 0
            ? BorderRadius.circular(radius)
            : BorderRadius.zero,
        child: CameraPreview(_cameraController!),
      );
    }
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_off_rounded,
                color: Colors.white38, size: 36),
            const SizedBox(height: 6),
            Text(
              _isCameraOn ? 'Camera không khả dụng' : 'Camera đã tắt',
              style:
                  const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ✅ Nút quay lại (chỉ 1 nút duy nhất)
          _buildBackButton(),
          GestureDetector(
            onTap: _stopRecording,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                  color: Colors.red[700],
                  borderRadius: BorderRadius.circular(20)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.stop, color: Colors.white, size: 14),
                  SizedBox(width: 5),
                  Text('DỪNG QUAY',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11)),
                ],
              ),
            ),
          ),
          _BlinkingTimer(label: _timerLabel),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return Center(
      child: GestureDetector(
        onTap: _startRecording,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.red[700],
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                  color: Colors.red.withValues(alpha: 0.4),
                  blurRadius: 16,
                  spreadRadius: 2),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mic_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('BẮT ĐẦU',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1)),
                  Text('lồng tiếng',
                      style:
                          TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraToggleBtn() {
    return GestureDetector(
      onTap: () => setState(() => _isCameraOn = !_isCameraOn),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isCameraOn
                  ? Icons.videocam_rounded
                  : Icons.videocam_off,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(_isCameraOn ? 'Tắt' : 'Bật',
                style:
                    const TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.red[700],
          borderRadius: BorderRadius.circular(16)),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Colors.white, size: 8),
          SizedBox(width: 5),
          Icon(Icons.videocam_rounded, color: Colors.white, size: 14),
          SizedBox(width: 4),
          Text('BẬT LIVE',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Blinking timer (tách widget riêng để AnimationController tự quản lý)
// ══════════════════════════════════════════════════════════════════════════════

class _BlinkingTimer extends StatefulWidget {
  final String label;
  const _BlinkingTimer({required this.label});

  @override
  State<_BlinkingTimer> createState() => _BlinkingTimerState();
}

class _BlinkingTimerState extends State<_BlinkingTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _anim,
            builder: (context2, child2) => Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: _anim.value),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            widget.label,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}