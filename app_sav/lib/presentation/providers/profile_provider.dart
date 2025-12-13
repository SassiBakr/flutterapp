// ==================== presentation/providers/profile_provider.dart ====================
import 'package:flutter/material.dart';
import '../../data/models/user_model.dart'; 
import 'package:app_sav/data/models/repositories/profile_repository.dart';

class ProfileProvider with ChangeNotifier {
  final ProfileRepository _profileRepository = ProfileRepository();
  
  UserModel? _profile;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isUpdating = false;
  
  UserModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isUpdating => _isUpdating;
  
  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _profile = await _profileRepository.getProfile();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> updateProfile(UserModel user) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _profile = await _profileRepository.updateProfile(user);
      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isUpdating = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> uploadPhoto(String filePath) async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final photoUrl = await _profileRepository.uploadPhoto(filePath);
      
      if (_profile != null) {
        _profile = _profile!.copyWith(photoUrl: photoUrl);
      }
      
      _isUpdating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isUpdating = false;
      notifyListeners();
      return false;
    }
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}