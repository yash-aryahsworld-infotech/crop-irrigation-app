import 'package:flutter/material.dart';
import '../models/prediction_model.dart'; // Assuming this model exists

class PredictionResultArea extends StatelessWidget {
  final bool isLoading;
  final String? apiError;
  final PredictionResult? predictionResult;

  const PredictionResultArea({
    super.key,
    required this.isLoading,
    required this.apiError,
    required this.predictionResult,
  });

  Widget _buildResultRow(String label, String value, IconData icon, {bool isPrimary = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: isPrimary ? Colors.blue : Colors.green.shade600, size: isPrimary ? 24 : 18),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isPrimary ? 16 : 14)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value, 
              style: TextStyle(
                fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal, 
                color: isPrimary ? Colors.blue.shade800 : Colors.black87,
                fontSize: isPrimary ? 18 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 50),
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text('Fetching data and calculating irrigation needs...'),
            ],
          ),
        ),
      );
    }
    
    if (apiError != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Card(
          color: Colors.red.shade50,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Operation Failed', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                const SizedBox(height: 8),
                Text(apiError!, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ),
      );
    }

    if (predictionResult == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 50),
        child: Center(
          child: Text(
            'Select a location method and enter field size to get the irrigation prediction.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Display Results
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 30),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Irrigation Prediction Result', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
            const Divider(height: 20),
            
            _buildResultRow('Location', predictionResult!.weatherLocation, Icons.map),
            _buildResultRow('Weather', '${predictionResult!.weatherDescription} (${predictionResult!.weatherTemp})', Icons.cloud),
            _buildResultRow('Field Size', '${predictionResult!.fieldSize} m²', Icons.crop_square),
            
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _buildResultRow(
                '💧 Required Water', 
                predictionResult!.requiredWater, 
                Icons.water_drop,
                isPrimary: true,
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('Calculation Reasoning:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(predictionResult!.reasoning),
          ],
        ),
      ),
    );
  }
}