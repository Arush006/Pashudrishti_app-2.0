import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AiService {
  static Future<Map<String, dynamic>> predictDisease({
    required List<String> symptoms,
    required String animalType,
  }) async {
    try {
      final response = await ApiService.post('/ai/predict-disease', {
        'symptoms': symptoms,
        'animalType': animalType,
      });

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'predictions': responseData['predictions']};
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Prediction failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> analyzeImage({
    required Uint8List imageBytes,
    required String fileName,
    required String fever,
    required String appetite,
    required String lesions,
  }) async {
    try {
      final token = await ApiService.getToken();
      final uri = Uri.parse('${ApiService.baseUrl}/ai/analyze-image');
      final request = http.MultipartRequest('POST', uri);

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['fever'] = fever;
      request.fields['appetite'] = appetite;
      request.fields['lesions'] = lesions;

      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: fileName,
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': responseData};
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Image analysis failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getChatResponse({
    required String query,
    required List<Map<String, String>> history,
  }) async {
    try {
      final response = await ApiService.post('/ai/chat', {
        'query': query,
        'conversationHistory': history,
      });

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message'] ?? ''};
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'error': responseData['error'] ?? 'Failed to get chat response'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getTreatmentRecommendations({
    required String disease,
    required String animalType,
  }) async {
    try {
      final response = await ApiService.post('/ai/treatment-recommendations', {
        'disease': disease,
        'animalType': animalType,
      });

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'disease': responseData['disease'],
          'description': responseData['description'],
          'treatment': responseData['treatment'],
        };
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Failed to get recommendations'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPredictionHistory() async {
    try {
      final response = await ApiService.get('/ai/prediction-history');
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'predictions': responseData['predictions']};
      } else {
        return {'success': false, 'error': responseData['error'] ?? 'Failed to get history'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
}
