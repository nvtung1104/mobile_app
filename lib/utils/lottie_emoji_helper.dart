import 'dart:math';

class LottieEmojiHelper {
  static final Random _random = Random();
  
  // Danh sách emoji Lottie cho các câu hỏi
  static final List<String> animalEmojis = [
    'assets/lottie/dog.json',
    'assets/lottie/rabbit.json',
    'assets/lottie/turtle.json',
    'assets/lottie/butterfly.json',
    'assets/lottie/bee.json',
    'assets/lottie/crab.json',
    'assets/lottie/octopus.json',
    'assets/lottie/fish.json',
    'assets/lottie/frog.json',
  ];
  
  static final List<String> fruitEmojis = [
    'assets/lottie/apple.json',
    'assets/lottie/banana.json',
    'assets/lottie/watermelon.json',
    'assets/lottie/strawberry.json',
    'assets/lottie/cherries.json',
    'assets/lottie/grapes.json',
    'assets/lottie/kiwi.json',
    'assets/lottie/peach.json',
    'assets/lottie/pineapple.json',
    'assets/lottie/orange.json',
  ];
  
  // Fallback emoji text nếu file không tồn tại
  static final Map<String, String> fallbackEmojis = {
    'assets/lottie/dog.json': '🐶',
    'assets/lottie/rabbit.json': '🐰',
    'assets/lottie/turtle.json': '🐢',
    'assets/lottie/butterfly.json': '🦋',
    'assets/lottie/bee.json': '🐝',
    'assets/lottie/crab.json': '🦀',
    'assets/lottie/octopus.json': '🐙',
    'assets/lottie/fish.json': '🐠',
    'assets/lottie/frog.json': '🐸',
    'assets/lottie/apple.json': '🍎',
    'assets/lottie/banana.json': '🍌',
    'assets/lottie/watermelon.json': '🍉',
    'assets/lottie/strawberry.json': '🍓',
    'assets/lottie/cherries.json': '🍒',
    'assets/lottie/grapes.json': '🍇',
    'assets/lottie/kiwi.json': '🥝',
    'assets/lottie/peach.json': '🍑',
    'assets/lottie/pineapple.json': '🍍',
    'assets/lottie/orange.json': '🍊',
  };
  
  // Lấy emoji ngẫu nhiên từ danh sách động vật
  static String getRandomAnimalEmoji() {
    return animalEmojis[_random.nextInt(animalEmojis.length)];
  }
  
  // Lấy emoji ngẫu nhiên từ danh sách trái cây
  static String getRandomFruitEmoji() {
    return fruitEmojis[_random.nextInt(fruitEmojis.length)];
  }
  
  // Lấy emoji ngẫu nhiên từ tất cả
  static String getRandomEmoji() {
    final allEmojis = [...animalEmojis, ...fruitEmojis];
    return allEmojis[_random.nextInt(allEmojis.length)];
  }
  
  // Lấy fallback emoji text
  static String getFallbackEmoji(String lottiePath) {
    return fallbackEmojis[lottiePath] ?? '🎨';
  }
}
