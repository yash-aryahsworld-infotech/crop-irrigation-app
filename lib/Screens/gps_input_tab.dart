import 'package:flutter/material.dart';

class GpsInputTab extends StatelessWidget {
  final VoidCallback onGetLocation;
  final bool isLocating;
  final TabController tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const GpsInputTab({
    super.key,
    required this.onGetLocation,
    required this.isLocating,
    required this.tabController,
    required this.currentLat,
    required this.currentLon,
    required this.currentLocationSource,
  });

  // Conditionally shows coordinates based on GPS state
  Widget _buildCurrentLocationDisplay() {
    bool hasCoords = currentLat != null && currentLon != null && currentLocationSource == 'GPS Coords';
    
    String message;
    Color color;

    if (hasCoords) {
      message = 'Selected: Lat ${currentLat!.toStringAsFixed(4)}, Lon ${currentLon!.toStringAsFixed(4)} (${currentLocationSource})';
      color = Colors.green.shade700;
    } else {
      message = 'No GPS location set yet.';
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
          const Text('Use your device\'s GPS/Location service to get the current field coordinates. Requires permission.', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: isLocating ? null : onGetLocation,
            icon: isLocating 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
              : const Icon(Icons.my_location),
            label: Text(isLocating ? 'Getting Location...' : 'Get Current Location'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
          ),
          const SizedBox(height: 10),
          _buildCurrentLocationDisplay(),
        ],
      ),
    );
  }
}