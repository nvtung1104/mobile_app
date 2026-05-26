enum TopicTab {
  quantity,      // Toán về lượng
  nineLevels,    // 9 levels toán
  decompose,     // Toán Tách Số
  compose,       // Toán Gộp Số
  dubbing,       // Lồng tiếng
  courses,       // Courses LittleFox
}

extension TopicTabExtension on TopicTab {
  String get title {
    switch (this) {
      case TopicTab.quantity:
        return 'Toán về lượng';
      case TopicTab.nineLevels:
        return '9 levels toán';
      case TopicTab.decompose:
        return 'Toán Tách Số';
      case TopicTab.compose:
        return 'Toán Gộp Số';
      case TopicTab.dubbing:
        return 'Lồng tiếng';
      case TopicTab.courses:
        return 'COURSES';
    }
  }
}
