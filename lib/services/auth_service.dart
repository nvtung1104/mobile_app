import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // ✅ Thay bằng URL API của bạn
  static const String baseUrl = 'https://your-api.com/api';

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ─── Token Management ───────────────────────────────────────────────────────

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    await _storage.write(key: _userKey, value: jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final data = await _storage.read(key: _userKey);
    if (data == null) return null;
    return jsonDecode(data);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }

  // ─── Login ──────────────────────────────────────────────────────────────────

  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['token'] ?? data['access_token'] ?? '';
        final user = data['user'] ?? data['data'] ?? {};
        await saveToken(token);
        await saveUser(user);
        return AuthResult.success(message: 'Đăng nhập thành công');
      } else {
        final message = data['message'] ?? data['error'] ?? 'Đăng nhập thất bại';
        return AuthResult.failure(message: message);
      }
    } catch (e) {
      return AuthResult.failure(message: 'Không thể kết nối server. Kiểm tra mạng!');
    }
  }

  // ─── Register ───────────────────────────────────────────────────────────────

  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = data['token'] ?? data['access_token'] ?? '';
        final user = data['user'] ?? data['data'] ?? {};
        if (token.isNotEmpty) {
          await saveToken(token);
          await saveUser(user);
        }
        return AuthResult.success(message: 'Đăng ký thành công');
      } else {
        final message = data['message'] ?? data['error'] ?? 'Đăng ký thất bại';
        return AuthResult.failure(message: message);
      }
    } catch (e) {
      return AuthResult.failure(message: 'Không thể kết nối server. Kiểm tra mạng!');
    }
  }

  // ─── Google Sign In ─────────────────────────────────────────────────────────

  static Future<AuthResult> loginWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return AuthResult.failure(message: 'Đã hủy đăng nhập Google');
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      // Gửi idToken lên backend để xác thực
      final response = await http.post(
        Uri.parse('$baseUrl/auth/google'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['token'] ?? data['access_token'] ?? '';
        final user = data['user'] ?? data['data'] ?? {};
        await saveToken(token);
        await saveUser(user);
        return AuthResult.success(message: 'Đăng nhập Google thành công');
      } else {
        return AuthResult.failure(message: data['message'] ?? 'Đăng nhập Google thất bại');
      }
    } catch (e) {
      return AuthResult.failure(message: 'Lỗi đăng nhập Google: ${e.toString()}');
    }
  }

  // ─── Facebook Sign In ────────────────────────────────────────────────────────
  // Đã xóa Facebook login

  // ─── Logout ─────────────────────────────────────────────────────────────────

  static Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ).timeout(const Duration(seconds: 10));
      }
    } catch (_) {}
    await clearSession();
    await _googleSignIn.signOut();
  }
}

// ─── Result Model ────────────────────────────────────────────────────────────

class AuthResult {
  final bool isSuccess;
  final String message;

  AuthResult._({required this.isSuccess, required this.message});

  factory AuthResult.success({required String message}) =>
      AuthResult._(isSuccess: true, message: message);

  factory AuthResult.failure({required String message}) =>
      AuthResult._(isSuccess: false, message: message);
}
