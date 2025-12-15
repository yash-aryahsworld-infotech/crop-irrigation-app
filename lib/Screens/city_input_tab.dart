import 'package:flutter/material.dart';

class CityInputTab extends StatelessWidget {
  final TextEditingController cityController;
  final TabController tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const CityInputTab({
    super.key,
    required this.cityController,
    required this.tabController,
    required this.currentLat,
    required this.currentLon,
    required this.currentLocationSource,
  });

  // Conditionally shows location status
  Widget _buildCurrentLocationDisplay(String cityText) {
    bool hasCity = cityText.isNotEmpty;
    
    String message;
    Color color;

    if (hasCity) {
      message = 'Selected: City $cityText (Ready to submit)';
      color = Colors.green.shade700;
    } else {
      message = 'No location selected for this method.';
      color = Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        message,
        style: TextStyle(color: color, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          TextFormField(
            controller: cityController,
            decoration: const InputDecoration(
              labelText: 'City Name',
              hintText: 'e.g., Paris, Mumbai',
              prefixIcon: Icon(Icons.location_city),
            ),
            // No need to update state in parent here, as the controller is read in _submitForm
          ),
          const SizedBox(height: 12),
          Text(
            'This tab sends the city name directly to the Django API for location lookup.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          // We use cityController.text directly here
          _buildCurrentLocationDisplay(cityController.text),
        ],
      ),
    );
  }
}