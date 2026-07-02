import 'dart:convert';
import 'api_service.dart';

class UserService {
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/user/dashboard');
      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'error': data['error'] ?? 'Failed to fetch dashboard'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> submitCase({
    required String animalType,
    required String breed,
    required String age,
    required String weight,
    required String location,
    required String fever,
    required String appetite,
    required String lesions,
    required String notes,
    String? imageUrl,
    Map<String, dynamic>? aiAnalysis,
  }) async {
    try {
      final response = await ApiService.post('/user/cases', {
        'animalType': animalType,
        'breed': breed,
        'age': age,
        'weight': weight,
        'location': location,
        'fever': fever,
        'appetite': appetite,
        'lesions': lesions,
        'notes': notes,
        'imageUrl': imageUrl,
        'aiAnalysis': aiAnalysis,
      });

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {'success': true, 'caseId': responseData['caseId'], 'aiAnalysis': responseData['aiAnalysis']};
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Failed to submit case'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getMyCases() async {
    try {
      final response = await ApiService.get('/user/cases');
      if (response.statusCode == 200) {
        return {'success': true, 'cases': jsonDecode(response.body)};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'error': data['error'] ?? 'Failed to fetch cases'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getNearbyDoctors() async {
    try {
      final response = await ApiService.get('/user/doctors');
      if (response.statusCode == 200) {
        return {'success': true, 'doctors': jsonDecode(response.body)};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'error': data['error'] ?? 'Failed to fetch doctors'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await ApiService.get('/user/profile');
      if (response.statusCode == 200) {
        return {'success': true, 'profile': jsonDecode(response.body)};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'error': data['error'] ?? 'Failed to fetch profile'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProfile(String name, String phone) async {
    try {
      final response = await ApiService.put('/user/profile', {
        'name': name,
        'phone': phone,
      });

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message'] ?? 'Profile updated successfully'};
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Failed to update profile'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
}
