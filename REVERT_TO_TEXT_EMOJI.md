# Quay lại sử dụng Emoji Text

Package `animated_emoji` có vấn đề với tên emoji không khớp. 
Quyết định: Quay lại sử dụng emoji text đơn giản (🍎, 🐶, etc.)

## Lý do:
- Package `animated_emoji` có tên emoji không chuẩn
- Emoji text đơn giản, dễ sử dụng, không cần dependency
- Performance tốt hơn
- Tương thích 100% với mọi platform

## Đã thực hiện:
1. ✅ Xóa `animated_emoji` từ pubspec.yaml
2. ✅ Cập nhật `emoji_helper.dart` - Sử dụng String thay vì AnimatedEmojiData
3. ⏳ Cần cập nhật các files còn lại để xóa import animated_emoji

## Files cần cập nhật:
- [ ] lib/models/question_model.dart - Xóa import, xóa animatedEmoji field
- [ ] lib/services/question_generator.dart - Xóa import, sử dụng String
- [ ] lib/screens/quantity_quiz_screen.dart - Xóa import, sử dụng Text() thay vì AnimatedEmoji()
- [ ] lib/screens/decompose_number_screen.dart - Xóa import, sử dụng Text() thay vì AnimatedEmoji()
- [ ] lib/screens/emoji_demo_screen.dart - Xóa hoặc cập nhật
