// ==================== presentation/providers/auth_provider.dart ====================
import 'package:flutter/material.dart';
import 'package:app_sav/data/models/user_model.dart';
import 'package:app_sav/data/models/repositories/auth_repository.dart';
import 'package:app_sav/data/models/services/socket_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;
  
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  
  AuthProvider() {
    checkAuthStatus();
  }
  
  Future<void> checkAuthStatus() async {
    _isAuthenticated = await _authRepository.isAuthenticated();
    if (_isAuthenticated) {
      _currentUser = await _authRepository.getCurrentUser();
      // Connecter le socket si authentifié
      try {
        await SocketService.connect();
      } catch (e) {
        print('Socket connection error: $e');
      }
    }
    notifyListeners();
  }
  
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final response = await _authRepository.login(email, password);
      _currentUser = UserModel.fromJson(response['user']);
      _isAuthenticated = true;
      
      // Connecter le socket après login
      try {
        await SocketService.connect();
      } catch (e) {
        print('Socket connection error: $e');
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> register(UserModel user, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final response = await _authRepository.register(user, password);
      _currentUser = UserModel.fromJson(response['user']);
      _isAuthenticated = true;
      
      // Connecter le socket après inscription
      await SocketService.connect();
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _authRepository.logout();
      
      // Déconnecter le socket
      SocketService.disconnect();
      
      _currentUser = null;
      _isAuthenticated = false;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void updateUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}