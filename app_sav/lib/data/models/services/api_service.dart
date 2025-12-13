// ==================== data/services/api_service.dart ====================
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app_sav/core/utils/shared_prefs.dart'; 
import 'package:app_sav/core/constants/api_constants.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await SharedPrefs.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
  static Future<Map<String, dynamic>> post(
    String endpoint, 
    Map<String, dynamic> body,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}$endpoint'),
        headers: headers,
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}$endpoint'),
        headers: headers,
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Une erreur est survenue');
    }
  }
  
  // Upload de fichier (photo de profil)
  static Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    String filePath,
    String fieldName,
  ) async {
    try {
      final token = await SharedPrefs.getToken();
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      
      final request = http.MultipartRequest('POST', uri);
      
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      
      // Pour le web, on doit gérer différemment
      if (filePath.startsWith('http')) {
        // C'est une URL web, on doit la télécharger d'abord
        final response = await http.get(Uri.parse(filePath));
        request.files.add(
          http.MultipartFile.fromBytes(
            fieldName,
            response.bodyBytes,
            filename: 'profile.jpg',
          ),
        );
      } else {
        // Fichier local
        request.files.add(
          await http.MultipartFile.fromPath(fieldName, filePath),
        );
      }
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // Vérifier si la réponse est du JSON
      if (response.headers['content-type']?.contains('application/json') != true) {
        throw Exception('Le serveur n\'a pas retourné de JSON. Statut: ${response.statusCode}');
      }
      
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur lors de l\'upload: $e');
    }
  }
}