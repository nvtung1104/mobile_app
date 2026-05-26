import 'dart:convert';
import 'package:http/http.dart' as http;

class CoursesService {
  static const String baseUrl = 'http://littlecat.test/api/v1';

  static const Map<String, String> _baseHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-Requested-With': 'XMLHttpRequest',
  };

  /// Fetch courses with pagination
  /// [page] - current page (default: 1)
  /// [perPage] - items per page (default: 20)
  /// [level] - optional filter: easy, medium, hard
  static Future<CoursesResult> getCourses({
    int page = 1,
    int perPage = 20,
    String? level,
  }) async {
    try {
      final queryParams = {'page': page.toString(), 'per_page': perPage.toString()};
      if (level != null && level.isNotEmpty) {
        queryParams['level'] = level;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/courses?$queryParams'),
        headers: _baseHeaders,
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return CoursesResult.success(
          message: data['message'] ?? '',
          courses: List<Map<String, dynamic>>.from(data['data']['courses'] ?? []),
          total: data['data']['total'] ?? 0,
          perPage: data['data']['per_page'] ?? perPage,
          currentPage: data['data']['current_page'] ?? 1,
          lastPage: data['data']['last_page'] ?? 1,
          hasMore: data['data']['has_more'] ?? false,
        );
      } else {
        return CoursesResult.failure(message: _extractMessage(data));
      }
    } catch (e) {
      return CoursesResult.failure(
          message: 'Không thể kết nối server. Kiểm tra mạng!');
    }
  }

  /// Get single course by slug
  static Future<CourseResult> getCourse(String slug) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/courses/$slug'),
        headers: _baseHeaders,
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return CourseResult.success(course: data['data']);
      } else {
        return CourseResult.failure(message: _extractMessage(data));
      }
    } catch (e) {
      return CourseResult.failure(message: 'Không thể tải course. Kiểm tra mạng!');
    }
  }

  static String _extractMessage(Map<String, dynamic> data) {
    if (data['message'] != null) return data['message'].toString();
    if (data['errors'] != null) {
      final errors = data['errors'] as Map<String, dynamic>;
      final first = errors.values.first;
      return first is List ? first.first.toString() : first.toString();
    }
    return 'Có lỗi xảy ra. Vui lòng thử lại.';
  }
}

// ─── Course Model ────────────────────────────────────────────────────────────

class CourseModel {
  final String id;
  final String slug;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? level;
  final String? price;
  final List<dynamic>? tags;
  final List<dynamic>? categories;
  final List<dynamic>? lessons;

  CourseModel({
    required this.id,
    required this.slug,
    required this.name,
    this.description,
    this.imageUrl,
    this.level,
    this.price,
    this.tags,
    this.categories,
    this.lessons,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] ?? '',
      slug: json['slug'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      imageUrl: json['image_url'],
      level: json['level'],
      price: json['price']?.toString(),
      tags: json['tags'] as List?,
      categories: json['categories'] as List?,
      lessons: json['lessons'] as List?,
    );
  }
}

// ─── Results ─────────────────────────────────────────────────────────────────

class CoursesResult {
  final bool isSuccess;
  final String message;
  final List<Map<String, dynamic>>? courses;
  final int? total;
  final int? perPage;
  final int? currentPage;
  final int? lastPage;
  final bool? hasMore;

  CoursesResult._({
    required this.isSuccess,
    required this.message,
    this.courses,
    this.total,
    this.perPage,
    this.currentPage,
    this.lastPage,
    this.hasMore,
  });

  factory CoursesResult.success({
    required String message,
    List<Map<String, dynamic>>? courses,
    int? total,
    int? perPage,
    int? currentPage,
    int? lastPage,
    bool? hasMore,
  }) =>
      CoursesResult._(
        isSuccess: true,
        message: message,
        courses: courses,
        total: total,
        perPage: perPage,
        currentPage: currentPage,
        lastPage: lastPage,
        hasMore: hasMore,
      );

  factory CoursesResult.failure({required String message}) =>
      CoursesResult._(isSuccess: false, message: message);
}

class CourseResult {
  final bool isSuccess;
  final String message;
  final Map<String, dynamic>? course;

  CourseResult._({
    required this.isSuccess,
    required this.message,
    this.course,
  });

  factory CourseResult.success({Map<String, dynamic>? course}) =>
      CourseResult._(isSuccess: true, message: '', course: course);

  factory CourseResult.failure({required String message}) =>
      CourseResult._(isSuccess: false, message: message);
}
