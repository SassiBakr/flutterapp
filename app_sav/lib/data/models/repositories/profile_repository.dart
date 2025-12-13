// ==================== data/repositories/profile_repository.dart ====================
import '../services/api_service.dart';
import 'package:app_sav/data/models/user_model.dart';
import 'package:app_sav/core/constants/api_constants.dart';
import 'package:app_sav/core/utils/shared_prefs.dart';

class ProfileRepository {
  Future<UserModel> getProfile() async {
    try {
      final response = await ApiService.get(ApiConstants.profile);
      final user = UserModel.fromJson(response['user']);
      
      // Mettre à jour les données locales
      await SharedPrefs.saveUser(user.toJson());
      
      return user;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du profil: $e');
    }
  }
  
  Future<UserModel> updateProfile(UserModel user) async {
    try {
      final response = await ApiService.put(
        ApiConstants.updateProfile,
        {
          'nom': user.nom,
          'prenom': user.prenom,
          'email': user.email,
          'telephone': user.telephone,
          'adresse': user.adresse,
        },
      );
      
      final updatedUser = UserModel.fromJson(response['user']);
      
      // Mettre à jour les données locales
      await SharedPrefs.saveUser(updatedUser.toJson());
      
      return updatedUser;
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }
  
  Future<String> uploadPhoto(String filePath) async {
    try {
      final response = await ApiService.uploadFile(
        ApiConstants.uploadPhoto,
        filePath,
        'photo',
      );
      
      return response['photo_url'];
    } catch (e) {
      throw Exception('Erreur lors de l\'upload de la photo: $e');
    }
  }
}