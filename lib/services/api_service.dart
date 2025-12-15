// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prediction_model.dart';

// --- CONFIGURATION ---
// IMPORTANT: Change this based on your environment!
const String _djangoBaseUrl = 'https://crop-irrigation-api.vercel.app'; // For Android Emulator
// const String _djangoBaseUrl = 'http://127.0.0.1:8000'; // For Flutter Web/Desktop
const String _apiEndpoint = 'api/predict/';

class ApiService {
  Future<PredictionResult> getIrrigationPrediction({
    String? city,
    double? latitude,
    double? longitude,
    required double fieldSize,
  }) async {
    final uri = Uri.parse('$_djangoBaseUrl/$_apiEndpoint');
    
    // Dynamically build the request body based on provided parameters
    final Map<String, dynamic> requestBody = {};

    if (city != null && city.isNotEmpty) {
      // Use city for Tab 1
      requestBody['city'] = city;
    } else if (latitude != null && longitude != null) {
      // Use lat/lon for Tab 2 and Tab 3
      requestBody['latitude'] = latitude;
      requestBody['longitude'] = longitude;
    } else {
      throw Exception('Missing required location data (city or latitude/longitude).');
    }

    requestBody['field_size_sq_meter'] = fieldSize;
    
    try {
      final response = await http.post(
        uri,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody), 
      );

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      // Check for success (200 OK)
      if (response.statusCode == 200) {
        return PredictionResult.fromJson(jsonResponse);
      } 
      // Handle Django API errors (400, 404, 500)
      else if (response.statusCode >= 400) {
        final String errorDetail = jsonResponse['error'] ?? 'API failed with status ${response.statusCode}.';
        return PredictionResult(
            weatherLocation: 'Error',
            weatherDescription: errorDetail,
            weatherTemp: 'N/A',
            fieldSize: 'N/A',
            requiredWater: 'N/A',
            reasoning: 'Error communicating with the backend API.',
            error: errorDetail
        );
      }
      else {
        throw Exception('Failed to load data with status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network Error: Could not connect to the server. Is Django running? Details: $e');
    }
  }
}