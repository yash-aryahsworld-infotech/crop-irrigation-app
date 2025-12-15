import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import './city_input_tab.dart';
import './gps_input_tab.dart';
import './manual_lat_lon_tab.dart';
import './prediction_result_area.dart';
import '../widgets/animated_button.dart';
import '../widgets/sidebar_navigation.dart';
import '../widgets/custom_bottom_nav.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  
  // --- Controllers and Keys (City & Field Size remain here for common use) ---
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _fieldSizeController = TextEditingController(text: '5000'); 
  // Global key for the ManualLatLonTab's form validation
  final GlobalKey<FormState> _manualFormKey = GlobalKey<FormState>();

  // --- Navigation State ---
  int _selectedNavIndex = 0; // 0: City, 1: GPS, 2: Manual

  // --- Location State for Submission ---
  PredictionResult? _predictionResult;
  bool _isLoading = false;
  String? _apiError;
  bool _isLocating = false; 
  
  // Location variables used for submission
  String? _city;
  double? _lat;
  double? _lon;
  String _currentLocationSource = 'City Name'; // Default source at startup

  @override
  void initState() {
    super.initState();
    // Set initial values for Manual Coords (index 2)
    _lat = 40.7128; // Default initial state
    _lon = -74.0060; // Default initial state
  }

  @override
  void dispose() {
    _cityController.dispose();
    _fieldSizeController.dispose();
    super.dispose();
  }

  // --- STATE MANAGEMENT FUNCTIONS ---

  // Called when navigation index changes
  void _onNavigationChanged(int index) {
    setState(() {
      _selectedNavIndex = index;
      _city = null;
      _lat = null;
      _lon = null;
      _apiError = null;
      _predictionResult = null; // Clear previous prediction result
      _currentLocationSource = index == 0 
          ? 'City Name' 
          : (index == 1 ? 'GPS Coords' : 'Manual Coords');
      
      // Re-load default coords for manual if returning to index 2
      if (index == 2) {
        _lat = 40.7128;
        _lon = -74.0060;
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

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      
      _updateLatLonState(position.latitude, position.longitude, 'GPS Coords');
      
      // Show SnackBar on success
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Current GPS location successfully acquired.', style: AppTextStyles.bodyMedium),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
          ),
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
  final int currentIndex = _selectedNavIndex;

  // --- STEP 1: RESET PREVIOUS ERRORS/RESULTS ---
  setState(() {
    _apiError = null;
    _predictionResult = null;
  });

  // --- STEP 2: INDEX-WISE VALIDATION & DATA SETUP ---

  // INDEX 0 → City Name
  if (currentIndex == 0) {
    _city = _cityController.text.trim();
    _lat = null;
    _lon = null;

    if (_city!.isEmpty) {
      setState(() => _apiError = 'Please enter a city name.');
      return;
    }
  }

  // INDEX 1 → GPS Location
  else if (currentIndex == 1) {
    _city = null;

    if (_lat == null || _lon == null || _currentLocationSource != 'GPS Coords') {
      setState(() => _apiError = 'Please use the "Get Current Location" button first to set coordinates.');
      return;
    }
  }

  // INDEX 2 → Manual Coordinates
  else if (currentIndex == 2) {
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

  // --- MAIN BUILD METHOD (Responsive Layout with Sidebar/Bottom Nav) ---
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isMobile = screenWidth < 600;
        
        return Scaffold(
          body: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
          bottomNavigationBar: isMobile
              ? CustomBottomNavigationBar(
                  selectedIndex: _selectedNavIndex,
                  onIndexChanged: _onNavigationChanged,
                )
              : null,
        );
      },
    );
  }

  // Desktop layout with sidebar
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar Navigation
        SidebarNavigation(
          selectedIndex: _selectedNavIndex,
          onIndexChanged: _onNavigationChanged,
        ),

        // Main Content Area
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0FDFA), // Teal-50
                  Color(0xFFEFF6FF), // Blue-50
                ],
              ),
            ),
            child: Column(
              children: [
                // Simple AppBar
                _buildAppBar(),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spacingXl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: _buildFormContent(false),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Mobile layout with bottom navigation
  Widget _buildMobileLayout() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0FDFA), // Teal-50
            Color(0xFFEFF6FF), // Blue-50
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Compact AppBar for mobile
            _buildMobileAppBar(),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                child: _buildFormContent(true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // App bar for desktop
  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingXl,
        vertical: AppTheme.spacingLg,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            _selectedNavIndex == 0
                ? 'City-Based Prediction'
                : _selectedNavIndex == 1
                    ? 'GPS-Based Prediction'
                    : 'Manual Coordinates',
            style: AppTextStyles.h5.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Icon(
            _selectedNavIndex == 0
                ? Icons.location_city
                : _selectedNavIndex == 1
                    ? Icons.gps_fixed
                    : Icons.pin_drop,
            color: AppColors.primary,
            size: 28,
          ),
        ],
      ),
    );
  }

  // Compact app bar for mobile
  Widget _buildMobileAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingMd,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingXs),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: const Icon(
              Icons.water_drop,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spacingSm),
          Text(
            'Smart Irrigation',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Form content (shared between mobile and desktop)
  Widget _buildFormContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- CONTENT BASED ON SELECTED INDEX ---
        _buildCurrentContent(),

        SizedBox(height: isMobile ? AppTheme.spacingMd : AppTheme.spacingLg),

        // --- FIELD SIZE (Shared by all) ---
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: _fieldSizeController,
            decoration: InputDecoration(
              labelText: 'Field Size (m²)',
              hintText: 'e.g., 5000',
              prefixIcon: const Icon(Icons.area_chart),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                borderSide:
                    BorderSide(color: AppColors.textTertiary.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTextStyles.bodyLarge,
            validator: (value) {
              final val = double.tryParse(value ?? '');
              if (val == null || val <= 0) {
                return 'Field size must be a positive number';
              }
              return null;
            },
          ),
        ),

        SizedBox(height: isMobile ? AppTheme.spacingMd : AppTheme.spacingLg),

        // --- SUBMIT BUTTON ---
        AnimatedButton(
          text: (_isLoading || _isLocating) ? 'Processing...' : 'Get Prediction',
          icon: Icons.calculate,
          onPressed: (_isLoading || _isLocating)
              ? null
              : () {
                  _submitForm(manualLat: _lat, manualLon: _lon);
                },
          isLoading: _isLoading || _isLocating,
          gradient: AppColors.primaryGradient,
          height: isMobile ? 56 : 56,
        ),

        // --- RESULT AREA ---
        PredictionResultArea(
          isLoading: _isLoading || _isLocating,
          apiError: _apiError,
          predictionResult: _predictionResult,
        ),
      ],
    );
  }

  // Helper method to build content based on selected index
  Widget _buildCurrentContent() {
    // RepaintBoundary removed - it was blocking touch events on TextField
    return switch (_selectedNavIndex) {
      0 => CityInputTab(
        cityController: _cityController,
        currentLat: _lat,
        currentLon: _lon,
        currentLocationSource: _currentLocationSource,
        tabController: null,
      ),
      1 => GpsInputTab(
        onGetLocation: _getLocationFromGPS,
        isLocating: _isLocating,
        currentLat: _lat,
        currentLon: _lon,
        currentLocationSource: _currentLocationSource,
        tabController: null,
      ),
      2 => ManualLatLonTab(
        formKey: _manualFormKey,
        onCoordsUpdate: _updateLatLonState,
        currentLat: _lat,
        currentLon: _lon,
        currentLocationSource: _currentLocationSource,
        tabController: null,
      ),
      _ => const SizedBox(),
    };
  }
}
