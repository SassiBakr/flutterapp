// ==================== core/constants/api_constants.dart ====================
class ApiConstants {
  // Base URL - À MODIFIER selon votre backend
  static const String baseUrl = 'http://localhost:3000/api';
  //static const String baseUrl = 'http://10.0.2.2:3000/api'; // Pour émulateur Android
  // static const String baseUrl = 'http://localhost:3000/api'; // Pour iOS Simulator
  // static const String baseUrl = 'https://votre-domaine.com/api'; // Pour production
  
  // Socket.IO URL
  //static const String socketUrl = 'http://10.0.2.2:3000';
  static const String socketUrl = 'http://localhost:3000';
  
  // Endpoints Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  
  // Endpoints Profile
  static const String profile = '/profile';
  static const String updateProfile = '/profile/update';
  static const String uploadPhoto = '/profile/upload-photo';
  
  // Endpoints Messaging
  static const String conversations = '/conversations';
  static const String messages = '/messages';
  static const String sendMessage = '/messages/send';
}