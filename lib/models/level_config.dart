import 'question_type.dart';

/// Cấu hình cho 9 cấp độ của LittleCat Maths
///
/// Nhóm 1  — Lv.1–3 : phạm vi 0 → 6   (bé mới bắt đầu)
/// Nhóm 2  — Lv.4–6 : phạm vi 0 → 20  (mở rộng)
/// Nhóm 3  — Lv.7–9 : phạm vi 20 → 100 (tư duy cao)
class LevelConfig {
  final int level;
  final int maxNumber;
  final bool hasHiddenNumber; // có ẩn số hay không
  final bool hasTensPlace;    // có chữ số hàng chục (Lv.8–9)
  final String icon;          // emoji icon từ UI
  final String description;   // mô tả ngắn

  const LevelConfig({
    required this.level,
    required this.maxNumber,
    required this.hasHiddenNumber,
    required this.hasTensPlace,
    required this.icon,
    required this.description,
  });

  /// Phạm vi số min (bắt đầu từ 0 trừ nhóm 3)
  int get minNumber => level >= 7 ? 20 : 0;

  String get displayName => 'Lv. $level';

  String get rangeLabel => '$minNumber–$maxNumber';

  /// Danh sách QuestionType được phép ở level này
  List<QuestionType> get allowedTypes {
    if (!hasHiddenNumber) {
      // Chỉ dạng không ẩn số
      return [QuestionType.findSum, QuestionType.findDiff];
    }
    // Tất cả 6 dạng
    return QuestionType.values;
  }
}

/// Toàn bộ 9 cấp độ — mapping chính xác từ ảnh web
const List<LevelConfig> kAllLevels = [
  LevelConfig(
    level: 1,
    maxNumber: 6,
    hasHiddenNumber: false,
    hasTensPlace: false,
    icon: '🌱',
    description: 'Không ẩn số',
  ),
  LevelConfig(
    level: 2,
    maxNumber: 6,
    hasHiddenNumber: true,
    hasTensPlace: false,
    icon: '🌿',
    description: 'Có ẩn số',
  ),
  LevelConfig(
    level: 3,
    maxNumber: 10,
    hasHiddenNumber: false,
    hasTensPlace: false,
    icon: '🌳',
    description: 'Không ẩn số',
  ),
  LevelConfig(
    level: 4,
    maxNumber: 10,
    hasHiddenNumber: true,
    hasTensPlace: false,
    icon: '🚀',
    description: 'Có ẩn số',
  ),
  LevelConfig(
    level: 5,
    maxNumber: 20,
    hasHiddenNumber: false,
    hasTensPlace: false,
    icon: '⚡',
    description: 'Không ẩn số',
  ),
  LevelConfig(
    level: 6,
    maxNumber: 20,
    hasHiddenNumber: true,
    hasTensPlace: false,
    icon: '⭐',
    description: 'Có ẩn số',
  ),
  LevelConfig(
    level: 7,
    maxNumber: 100,
    hasHiddenNumber: false,
    hasTensPlace: false,
    icon: '🔥',
    description: 'Không ẩn số, không có nhỏ',
  ),
  LevelConfig(
    level: 8,
    maxNumber: 100,
    hasHiddenNumber: true,
    hasTensPlace: true,
    icon: '💎',
    description: 'Có ẩn số, không có nhỏ',
  ),
  LevelConfig(
    level: 9,
    maxNumber: 100,
    hasHiddenNumber: true,
    hasTensPlace: true,
    icon: '👑',
    description: 'Có ẩn số, có nhỏ hàng chục',
  ),
];

/// Lấy config theo level number (1-based)
LevelConfig getLevelConfig(int level) {
  assert(level >= 1 && level <= 9, 'Level phải từ 1 đến 9');
  return kAllLevels[level - 1];
}
