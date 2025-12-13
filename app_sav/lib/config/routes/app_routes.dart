// ==================== config/routes/app_routes.dart ====================
import 'package:flutter/material.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/profile/profile_screen.dart';
import '../../presentation/screens/auth/profile/edit_profile_screen.dart';
import '../../presentation/screens/auth/messaging/conversations_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
//import '../../presentation/screens/auth/messaging/chat_screen.dart'; 

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String conversations = '/conversations';
  
  static Map<String, WidgetBuilder> get routes {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      home: (context) => const HomeScreen(),
      profile: (context) => const ProfileScreen(),
      editProfile: (context) => const EditProfileScreen(),
      conversations: (context) => const ConversationsScreen(),
    };
  }
}
