import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';
import '../models/user_profile.dart';

class AuthService {
  AuthService(this._api);
  final ApiClient _api;

  Future<UserProfile> login(String email, String password) async {
    final res = await _api.post('/auth/login', body: {'email': email, 'password': password});
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final token = json['token'] as String?;
    if (token != null) await TokenStore.save(token);
    return me();
  }

  Future<UserProfile> register(String email, String password) async {
    final res = await _api.post('/auth/register', body: {'email': email, 'password': password});
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final token = json['token'] as String?;
    if (token != null) await TokenStore.save(token);
    return me();
  }

  Future<UserProfile> me() async {
    final res = await _api.get('/auth/me');
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return UserProfile.fromJson(json);
  }

  Future<void> resetPassword(String email) async {
    await _api.post('/auth/reset', body: {'email': email});
  }

  Future<void> logout() async => TokenStore.clear();
}

