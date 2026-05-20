import 'package:kiplpunch/models/app_user.dart';
import 'package:kiplpunch/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  AuthSession({required this.token, required this.user});
  final String token;
  final AppUser user;
}

class AuthService {
  final ApiClient _client = ApiClient();

  Future<AuthSession> loginEmployee(String email, String password) async {
    final data = await _client.post('/auth/login', {'email': email, 'password': password});
    return _saveSession(data);
  }

  Future<AuthSession> loginAdmin(String username, String password) async {
    final data = await _client.post('/auth/admin/login', {'username': username, 'password': password});
    return _saveSession(data);
  }

  Future<AuthSession> _saveSession(dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['token'] as String);
    await prefs.setString('role', data['user']['role'] as String);
    return AuthSession(token: data['token'] as String, user: AppUser.fromJson(data['user']));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
