import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static const String baseUrl = 'http://littlecat.test/api/v1';

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  static const Map<String, String> _baseHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-Requested-With': 'XMLHttpRequest',
  };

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
        headers: _baseHeaders,
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_name': 'Flutter App',
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final payload = data['data'] ?? data;
        final token = payload['token'] ?? payload['access_token'] ?? '';
        final user = payload['user'] ?? {};
        await saveToken(token.toString());
        await saveUser(user is Map ? Map<String, dynamic>.from(user) : {});
        return AuthResult.success(message: data['message'] ?? 'Đăng nhập thành công');
      } else if (response.statusCode == 401) {
        await clearSession();
        return AuthResult.failure(message: data['message'] ?? 'Email hoặc mật khẩu không đúng');
      } else {
        return AuthResult.failure(message: _extractMessage(data));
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
        headers: _baseHeaders,
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
          'type': 1,
          'device_name': 'Flutter App',
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final payload = data['data'] ?? data;
        final token = payload['token'] ?? payload['access_token'] ?? '';
        final user = payload['user'] ?? {};
        if (token.toString().isNotEmpty) {
          await saveToken(token.toString());
          await saveUser(user is Map ? Map<String, dynamic>.from(user) : {});
        }
        return AuthResult.success(message: data['message'] ?? 'Đăng ký thành công');
      } else {
        return AuthResult.failure(message: _extractMessage(data));
      }
    } catch (e) {
      return AuthResult.failure(message: 'Không thể kết nối server. Kiểm tra mạng!');
    }
  }

  // ─── Change Password ─────────────────────────────────────────────────────────

  static Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        return AuthResult.failure(message: 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: {
          ..._baseHeaders,
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        }),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return AuthResult.success(message: data['message'] ?? 'Đổi mật khẩu thành công');
      } else if (response.statusCode == 401) {
        await clearSession();
        return AuthResult.failure(message: 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.');
      } else {
        return AuthResult.failure(message: _extractMessage(data));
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

      final response = await http.post(
        Uri.parse('$baseUrl/auth/google'),
        headers: _baseHeaders,
        body: jsonEncode({'id_token': idToken}),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final payload = data['data'] ?? data;
        final token = payload['token'] ?? payload['access_token'] ?? '';
        final user = payload['user'] ?? {};
        await saveToken(token.toString());
        await saveUser(user is Map ? Map<String, dynamic>.from(user) : {});
        return AuthResult.success(message: data['message'] ?? 'Đăng nhập Google thành công');
      } else {
        return AuthResult.failure(message: data['message'] ?? 'Đăng nhập Google thất bại');
      }
    } catch (e) {
      return AuthResult.failure(message: 'Lỗi đăng nhập Google: ${e.toString()}');
    }
  }

  // ─── Logout ─────────────────────────────────────────────────────────────────

  static Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            ..._baseHeaders,
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 10));
      }
    } catch (_) {}
    try {
      await clearSession();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }

  // ─── Token Verification ──────────────────────────────────────────────────────

  /// Returns false (and clears session) if token is revoked or expired (401).
  static Future<bool> verifyToken() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) return false;

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          ..._baseHeaders,
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 401) {
        await clearSession();
        return false;
      }
      return response.statusCode == 200;
    } catch (_) {
      return true; // network error → assume still logged in, don't force logout
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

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
