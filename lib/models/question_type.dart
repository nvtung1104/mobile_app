/// 6 dạng bài toán theo littlecat.vn/maths#qtypes
///
/// Chia 2 nhóm:
///   Cộng (addition):  findSum, missingAddend1, missingAddend2
///   Trừ (subtraction): findDiff, missingMinuend, missingSubtrahend
enum QuestionType {
  /// Tìm Tổng — A + B = ?  (Cộng, không ẩn số)
  findSum,

  /// Tìm Hiệu — A - B = ?  (Trừ, không ẩn số)
  findDiff,

  /// Ẩn Số Hạng Đầu — ? + B = C  (Cộng, có ẩn số)
  missingAddend1,

  /// Ẩn Số Hạng Sau — A + ? = C  (Cộng, có ẩn số)
  missingAddend2,

  /// Ẩn Số Bị Trừ — ? - B = C  (Trừ, có ẩn số)
  missingMinuend,

  /// Ẩn Số Trừ Giữa — A - ? = C  (Trừ, có ẩn số)
  missingSubtrahend,
}

extension QuestionTypeX on QuestionType {
  String get displayName {
    switch (this) {
      case QuestionType.findSum:
        return 'Tìm Tổng';
      case QuestionType.findDiff:
        return 'Tìm Hiệu';
      case QuestionType.missingAddend1:
        return 'Ẩn Số Hạng Đầu';
      case QuestionType.missingAddend2:
        return 'Ẩn Số Hạng Sau';
      case QuestionType.missingMinuend:
        return 'Ẩn Số Bị Trừ';
      case QuestionType.missingSubtrahend:
        return 'Ẩn Số Trừ Giữa';
    }
  }

  /// Công thức hiển thị (? = ô cần điền)
  String get formula {
    switch (this) {
      case QuestionType.findSum:
        return 'A + B = ?';
      case QuestionType.findDiff:
        return 'A − B = ?';
      case QuestionType.missingAddend1:
        return '? + B = C';
      case QuestionType.missingAddend2:
        return 'A + ? = C';
      case QuestionType.missingMinuend:
        return '? − B = C';
      case QuestionType.missingSubtrahend:
        return 'A − ? = C';
    }
  }

  bool get isAddition =>
      this == QuestionType.findSum ||
      this == QuestionType.missingAddend1 ||
      this == QuestionType.missingAddend2;

  bool get hasHiddenNumber =>
      this != QuestionType.findSum && this != QuestionType.findDiff;
}

/// 4 tab chủ đề toán từ app
enum TopicTab {
  /// Toán về lượng — đếm, so sánh số lượng hình ảnh
  quantityMath,

  /// 9 levels toán — cộng trừ theo cấp độ (core feature)
  nineLevels,

  /// Toán Tách Số — phân tách số thành 2 phần
  splitNumber,

  /// Toán Gộp Số — gộp các phần thành tổng
  mergeNumber,
}

extension TopicTabX on TopicTab {
  String get label {
    switch (this) {
      case TopicTab.quantityMath:
        return 'Toán về lượng';
      case TopicTab.nineLevels:
        return '9 levels toán';
      case TopicTab.splitNumber:
        return 'Toán Tách Số';
      case TopicTab.mergeNumber:
        return 'Toán Gộp Số';
    }
  }
}
