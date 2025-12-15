// lib/models/prediction_model.dart
class PredictionResult {
  final String weatherLocation;
  final String weatherDescription;
  final String weatherTemp;
  final String fieldSize;
  final String requiredWater;
  final String reasoning;
  final String? error;

  PredictionResult({
    required this.weatherLocation,
    required this.weatherDescription,
    required this.weatherTemp,
    required this.fieldSize,
    required this.requiredWater,
    required this.reasoning,
    this.error,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      weatherLocation: json['weather_location'] ?? 'N/A',
      weatherDescription: json['weather_description'] ?? 'N/A',
      weatherTemp: json['weather_temp'] ?? 'N/A',
      fieldSize: json['field_size'] ?? 'N/A',
      requiredWater: json['required_water'] ?? 'N/A',
      reasoning: json['reasoning'] ?? 'N/A',
      error: json['error'],
    );
  }
}