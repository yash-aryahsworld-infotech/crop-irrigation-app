import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import './location_input_tabs.dart';
import './prediction_result_area.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> with SingleTickerProviderStateMixin {
  
  // --- Controllers and Keys (City & Field Size remain here for common use) ---
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _fieldSizeController = TextEditingController(text: '5000'); 
  // Global key for the ManualLatLonTab's form validation
  final GlobalKey<FormState> _manualFormKey = GlobalKey<FormState>();

  // --- Location State for Submission ---
  PredictionResult? _predictionResult;
  bool _isLoading = false;
  String? _apiError;
  bool _isLocating = false; 
  
  // Location variables used for submission
  String? _city;
  double? _lat;
  double? _lon;
  String _currentLocationSource = 'Manual Coords'; // Default source at startup

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); 
    
    // Set initial values for Manual Coords tab (which is tab 2)
    _lat = 40.7128; // Default initial state
    _lon = -74.0060; // Default initial state

    // Reset location state when switching tabs
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _resetLocationState(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cityController.dispose();
    _fieldSizeController.dispose();
    super.dispose();
  }

  // --- STATE MANAGEMENT FUNCTIONS ---

  // Called when a tab switch happens
  void _resetLocationState(int tabIndex) {
    setState(() {
      _city = null;
      _lat = null;
      _lon = null;
      _apiError = null;
      _predictionResult = null; // Clear previous prediction result
      _currentLocationSource = tabIndex == 0 
          ? 'City Name' 
          : (tabIndex == 1 ? 'GPS/Location' : 'Manual Coords');
      
      // Re-load default/current manual coords if returning to tab 2
      if (tabIndex == 2) {
        // Since the controllers are managed in the tab, we trust them to hold the value
        // The child component will update the lat/lon state on submission.
        // For now, we only need to reset the logical lat/lon for *other* tabs.
        // We'll rely on the manual tab to manage its own controllers.
      }
    });
  }

  // Updates lat/lon state, typically called by the GPS tab or the manual tab's update logic
  void _updateLatLonState(double lat, double lon, String source) {
      setState(() {
        _lat = lat;
        _lon = lon;
        _city = null;
        _currentLocationSource = source;
        _apiError = null; // Clear any previous errors on successful location retrieval
        _predictionResult = null; // Clear previous prediction result
      });
  }

  // --- GPS LOGIC (Remains in main screen as it deals with package functions) ---

  void _startLocating() {
    setState(() {
      _isLocating = true;
      _apiError = null;
      _predictionResult = null; // Clear previous prediction result
    });
  }

  void _stopLocating() {
    setState(() {
      _isLocating = false;
    });
  }

  void _handleLocationError(String error) {
    setState(() => _apiError = error);
    _stopLocating();
  }

  Future<void> _getLocationFromGPS() async {
    _startLocating();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _handleLocationError('Location services are disabled. Please enable them.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _handleLocationError('Location permissions are denied. Grant permissions in settings.');
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _handleLocationError('Location permissions are permanently denied. Cannot proceed.');
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      
      _updateLatLonState(position.latitude, position.longitude, 'GPS Coords');
      
      // Show SnackBar on success
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Current GPS location successfully acquired.'))
        );
      }
    } catch (e) {
      _handleLocationError('Failed to get GPS location: ${e.toString()}');
    } finally {
      _stopLocating();
    }
  }


// --- API CALL FUNCTION ---
Future<void> _submitForm({double? manualLat, double? manualLon}) async {
  final int currentTabIndex = _tabController.index;

  // --- STEP 1: RESET PREVIOUS ERRORS/RESULTS ---
  setState(() {
    _apiError = null;
    _predictionResult = null;
  });

  // --- STEP 2: TAB-WISE VALIDATION & DATA SETUP ---

  // TAB 0 → City Name
  if (currentTabIndex == 0) {
    _city = _cityController.text.trim();
    _lat = null;
    _lon = null;

    if (_city!.isEmpty) {
      setState(() => _apiError = 'Please enter a city name.');
      return;
    }
  }

  // TAB 1 → GPS Location
  else if (currentTabIndex == 1) {
    _city = null;

    if (_lat == null || _lon == null || _currentLocationSource != 'GPS Coords') {
      setState(() => _apiError = 'Please use the "Get Current Location" button first to set coordinates.');
      return;
    }
  }

  // TAB 2 → Manual Coordinates
  else if (currentTabIndex == 2) {
    // Validate the manual form key (only for the manual tab)
    if (_manualFormKey.currentState == null || !_manualFormKey.currentState!.validate()) {
      setState(() => _apiError = 'Please correct the manual coordinate inputs.');
      return;
    }

    // Set lat/lon from the values passed from the ManualLatLonTab widget
    if (manualLat == null || manualLon == null) {
      setState(() => _apiError = 'Invalid latitude or longitude values.');
      return;
    }
    _lat = manualLat;
    _lon = manualLon;
    _city = null; // Ensure city is null when using coordinates
  }

  // --- STEP 3: COMMON FIELD SIZE VALIDATION (Run validation explicitly) ---
  final double? fieldSize = double.tryParse(_fieldSizeController.text);

  if (fieldSize == null || fieldSize <= 0) {
    // Manually trigger error if validation passed on manual tab, but common field failed.
    setState(() => _apiError = 'Field size must be a positive number.');
    return;
  }


  // --- STEP 4: API CALL ---
  setState(() {
    _isLoading = true;
  });

  try {
    final result = await ApiService().getIrrigationPrediction(
      city: _city,
      latitude: _lat,
      longitude: _lon,
      fieldSize: fieldSize,
    );

    setState(() {
      _predictionResult = result;
    });
  } catch (e) {
    setState(() {
      _apiError = e.toString().replaceFirst('Exception: ', '');
    });
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  // --- MAIN BUILD METHOD (Responsive Layout) ---
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isMobile = screenWidth < 600;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Smart Irrigation Predictor'),
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey.shade400,
              indicatorColor: Colors.green,
              tabs: const [
                Tab(text: 'City Name', icon: Icon(Icons.location_city)),
                Tab(text: 'GPS/Location', icon: Icon(Icons.gps_fixed)),
                Tab(text: 'Manual Lat/Lon', icon: Icon(Icons.pin_drop)),
              ],
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isMobile ? screenWidth : 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    
                    // --- LOCATION TABS CONTENT ---
                    LocationInputTabs(
                      tabController: _tabController,
                      cityController: _cityController,
                      manualFormKey: _manualFormKey,
                      isLocating: _isLocating,
                      lat: _lat,
                      lon: _lon,
                      currentLocationSource: _currentLocationSource,
                      onGetLocation: _getLocationFromGPS,
                      onManualCoordsUpdate: _updateLatLonState,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // --- FIELD SIZE (Shared by all tabs) ---
                    TextFormField(
                      controller: _fieldSizeController,
                      decoration: const InputDecoration(
                        labelText: 'Field Size (m²)',
                        hintText: 'e.g., 5000',
                        prefixIcon: Icon(Icons.area_chart),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      // Common validation logic for the field size
                      validator: (value) {
                        final val = double.tryParse(value ?? '');
                        if (val == null || val <= 0) { return 'Field size must be a positive number'; }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // --- SUBMIT BUTTON ---
                    Builder(
                      builder: (context) {
                        return ElevatedButton.icon(
                          onPressed: (_isLoading || _isLocating) ? null : () {
                            // The ManualLatLonTab provides its controllers' values via context/key,
                            // but for simplicity and to centralize logic, we will pass them here
                            // if the manual tab is active.
                            // However, since we've refactored, the manual tab must ensure the
                            // lat/lon in the state is up-to-date *before* submission validation.
                            // We will rely on the ManualLatLonTab's onChanged to keep the main
                            // screen's _lat/_lon state updated for this to work seamlessly.
                            _submitForm(manualLat: _lat, manualLon: _lon);
                          },
                          icon: (_isLoading || _isLocating) ? const SizedBox(
                            width: 20, 
                            height: 20, 
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ) : const Icon(Icons.calculate),
                          label: Text((_isLoading || _isLocating) ? 'Processing...' : 'Get Prediction'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        );
                      }
                    ),

                    // --- RESULT AREA ---
                    PredictionResultArea(
                      isLoading: _isLoading || _isLocating,
                      apiError: _apiError,
                      predictionResult: _predictionResult,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}