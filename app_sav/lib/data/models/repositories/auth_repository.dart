// ==================== data/repositories/auth_repository.dart ====================
import '../services/api_service.dart';
import 'package:app_sav/data/models/user_model.dart';
import 'package:app_sav/core/constants/api_constants.dart';
import 'package:app_sav/core/utils/shared_prefs.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await ApiService.post(
        ApiConstants.login,
        {
          'email': email,
          'password': password,
        },
      );
      
      // Sauvegarder le token et les infos utilisateur
      if (response['token'] != null) {
        await SharedPrefs.saveToken(response['token']);
      }
      
      if (response['user'] != null) {
        await SharedPrefs.saveUser(response['user']);
      }
      
      return response;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
  Future<Map<String, dynamic>> register(UserModel user, String password) async {
    try {
      final response = await ApiService.post(
        ApiConstants.register,
        {
          'nom': user.nom,
          'prenom': user.prenom,
          'email': user.email,
          'telephone': user.telephone,
          'adresse': user.adresse,
          'password': password,
          'type_user': 'client',
        },
      );
      
      // Sauvegarder le token et les infos utilisateur
      if (response['token'] != null) {
        await SharedPrefs.saveToken(response['token']);
      }
      
      if (response['user'] != null) {
        await SharedPrefs.saveUser(response['user']);
      }
      
      return response;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
  Future<void> logout() async {
    try {
      await ApiService.post(ApiConstants.logout, {});
    } catch (e) {
      // Continuer même en cas d'erreur
    } finally {
      await SharedPrefs.clear();
    }
  }
  
  Future<UserModel?> getCurrentUser() async {
    final userData = await SharedPrefs.getUser();
    if (userData != null) {
      return UserModel.fromJson(userData);
    }
    return null;
  }
  
  Future<bool> isAuthenticated() async {
    return await SharedPrefs.hasToken();
  }
}