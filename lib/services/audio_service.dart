import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:io' show Platform;
import 'settings_service.dart';

class AudioService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  // ✅ Static flag để check từ bất kỳ đâu
  static bool soundEnabled = true;

  // ✅ Load setting khi khởi tạo
  static Future<void> loadSettings() async {
    soundEnabled = await SettingsService.getSoundEnabled();
  }

  AudioService() {
    _initTts();
    loadSettings(); // Load setting ngay khi tạo instance
  }

  Future<void> _initTts() async {
    try {
      if (Platform.isAndroid) {
        // ✅ FIX: Không hardcode engine, để hệ thống tự chọn engine mặc định
        // Chỉ set engine nếu chắc chắn có, không thì bỏ qua
        final engines = await _flutterTts.getEngines;
        debugPrint('Available TTS engines: $engines');

        // Ưu tiên Google TTS nếu có, không thì dùng mặc định
        if (engines != null && engines.contains("com.google.android.tts")) {
          await _flutterTts.setEngine("com.google.android.tts");
        }
        // Không set gì thêm cho Android ở đây
      }

      // ✅ FIX: setIosAudioCategory chỉ gọi trên iOS
      if (Platform.isIOS) {
        await _flutterTts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          ],
          IosTextToSpeechAudioMode.voicePrompt,
        );
      }

      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.2);

      // ✅ FIX: awaitSpeakCompletion(false) để không block UI
      // Logic game tự dùng Future.delayed thay vì chờ TTS xong
      await _flutterTts.awaitSpeakCompletion(false);

      _isInitialized = true;
      debugPrint('TTS initialized successfully');
    } catch (e) {
      debugPrint("TTS initialization error: $e");
      _isInitialized = false;
    }
  }

  // ✅ Helper: speak an toàn, không throw, không block
  Future<void> _speak(String text) async {
    if (!_isInitialized) return;
    if (!soundEnabled) return; // ✅ Check setting trước khi speak
    try {
      await _flutterTts.stop(); // dừng nếu đang nói
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("TTS speak error: $e");
    }
  }

  Future<void> speakNumber(int number) => _speak(number.toString());

  Future<void> speakText(String text) => _speak(text);

  Future<void> speakCorrect() => _speak("Correct!");

  Future<void> speakWrong() => _speak("Try again!");

  Future<void> speakPerfect() => _speak("Perfect! You got all answers correct!");

  Future<void> speakGreatJob() => _speak("Great job!");

  Future<void> speakKeepTrying() => _speak("Keep trying! You can do it!");

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint("TTS stop error: $e");
    }
  }

  void dispose() {
    _flutterTts.stop();
  }
}