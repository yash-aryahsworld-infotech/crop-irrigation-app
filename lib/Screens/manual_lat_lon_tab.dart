import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ManualLatLonTab extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(double lat, double lon, String source) onCoordsUpdate;
  final TabController tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const ManualLatLonTab({
    super.key,
    required this.formKey,
    required this.onCoordsUpdate,
    required this.tabController,
    required this.currentLat,
    required this.currentLon,
    required this.currentLocationSource,
  });

  @override
  State<ManualLatLonTab> createState() => _ManualLatLonTabState();
}

class _ManualLatLonTabState extends State<ManualLatLonTab> {
  // Internal controllers to manage the text fields
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize with the parent's current values (which are defaults)
    _latController.text = widget.currentLat?.toStringAsFixed(4) ?? '40.7128';
    _lonController.text = widget.currentLon?.toStringAsFixed(4) ?? '-74.0060';
  }

  @override
  void dispose() {
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  // Helper to ensure the parent state is updated when text changes
  void _handleCoordChange() {
    final lat = double.tryParse(_latController.text);
    final lon = double.tryParse(_lonController.text);
    if (lat != null && lon != null) {
      widget.onCoordsUpdate(lat, lon, 'Manual Coords');
    }
    // Note: Validation is done on submit via the formKey
  }

  // Conditionally shows coordinates based on manual input state
  Widget _buildCurrentLocationDisplay() {
    // Only show current coordinates if the current tab is the manual one
    // or if the coordinates came from GPS and the user is viewing here.
    bool isManualOrGps = widget.currentLocationSource == 'Manual Coords' || widget.currentLocationSource == 'GPS Coords';
    bool hasCoords = widget.currentLat != null && widget.currentLon != null && isManualOrGps;
    
    String message;
    Color color;

    if (hasCoords) {
      message = 'Selected: Lat ${widget.currentLat!.toStringAsFixed(4)}, Lon ${widget.currentLon!.toStringAsFixed(4)} (${widget.currentLocationSource})';
      color = Colors.green.shade700;
    } else {
      message = 'Enter Latitude and Longitude.';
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
    return Form(
      key: widget.formKey, // Used for manual field validation
      child: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          children: [
            // Latitude Field
            TextFormField(
              controller: _latController,
              decoration: const InputDecoration(labelText: 'Latitude', hintText: 'e.g., 40.7128', prefixIcon: Icon(Icons.location_on)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) => _handleCoordChange(),
              validator: (value) {
                final val = double.tryParse(value ?? '');
                if (val == null || val < -90 || val > 90) { return 'Enter valid Lat (-90 to 90)'; }
                return null;
              },
              inputFormatters: [ FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')), ],
            ),
            const SizedBox(height: 16),
            // Longitude Field
            TextFormField(
              controller: _lonController,
              decoration: const InputDecoration(labelText: 'Longitude', hintText: 'e.g., -74.0060', prefixIcon: Icon(Icons.location_on_outlined)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) => _handleCoordChange(),
              validator: (value) {
                final val = double.tryParse(value ?? '');
                if (val == null || val < -180 || val > 180) { return 'Enter valid Lon (-180 to 180)'; }
                return null;
              },
              inputFormatters: [ FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')), ],
            ),
            const SizedBox(height: 10),
            _buildCurrentLocationDisplay(),
          ],
        ),
      ),
    );
  }
}