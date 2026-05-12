import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'dart:io';
import '../utils/lottie_emoji_helper.dart';

/// Widget hiển thị Lottie emoji với fallback sang text emoji
class LottieEmojiWidget extends StatelessWidget {
  final String lottiePath;
  final double size;
  final bool animate;

  const LottieEmojiWidget({
    super.key,
    required this.lottiePath,
    required this.size,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkFileExists(),
      builder: (context, snapshot) {
        // Nếu file tồn tại, hiển thị Lottie
        if (snapshot.hasData && snapshot.data == true) {
          return SizedBox(
            width: size,
            height: size,
            child: Lottie.asset(
              lottiePath,
              width: size,
              height: size,
              fit: BoxFit.contain,
              animate: animate,
              repeat: true,
              errorBuilder: (context, error, stackTrace) {
                // Fallback nếu Lottie lỗi
                return _buildFallbackEmoji();
              },
            ),
          );
        }
        
        // Fallback sang text emoji
        return _buildFallbackEmoji();
      },
    );
  }

  Future<bool> _checkFileExists() async {
    try {
      // Kiểm tra file có tồn tại không
      final file = File(lottiePath.replaceFirst('assets/', ''));
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  Widget _buildFallbackEmoji() {
    final fallbackEmoji = LottieEmojiHelper.getFallbackEmoji(lottiePath);
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(
          fallbackEmoji,
          style: TextStyle(fontSize: size * 0.8),
        ),
      ),
    );
  }
}
