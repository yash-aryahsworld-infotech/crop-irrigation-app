import 'package:flutter/material.dart';
import './city_input_tab.dart';
import './gps_input_tab.dart';
import './manual_lat_lon_tab.dart';

class LocationInputTabs extends StatelessWidget {
  final TabController tabController;
  final TextEditingController cityController;
  final GlobalKey<FormState> manualFormKey;
  final bool isLocating;
  final double? lat;
  final double? lon;
  final String currentLocationSource;
  final VoidCallback onGetLocation;
  final Function(double lat, double lon, String source) onManualCoordsUpdate;

  const LocationInputTabs({
    super.key,
    required this.tabController,
    required this.cityController,
    required this.manualFormKey,
    required this.isLocating,
    required this.lat,
    required this.lon,
    required this.currentLocationSource,
    required this.onGetLocation,
    required this.onManualCoordsUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420, // Increased height for better visual balance
      child: TabBarView(
        controller: tabController,
        // The main screen's listener handles the state reset on tab switch
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          CityInputTab(
            cityController: cityController,
            currentLat: lat,
            currentLon: lon,
            currentLocationSource: currentLocationSource,
            tabController: tabController,
          ),
          GpsInputTab(
            onGetLocation: onGetLocation,
            isLocating: isLocating,
            currentLat: lat,
            currentLon: lon,
            currentLocationSource: currentLocationSource,
            tabController: tabController,
          ),
          ManualLatLonTab(
            formKey: manualFormKey,
            onCoordsUpdate: onManualCoordsUpdate,
            currentLat: lat,
            currentLon: lon,
            currentLocationSource: currentLocationSource,
            tabController: tabController,
          ),
        ],
      ),
    );
  }
}