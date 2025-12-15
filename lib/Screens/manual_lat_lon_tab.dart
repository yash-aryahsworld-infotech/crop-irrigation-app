import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';

class ManualLatLonTab extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(double lat, double lon, String source) onCoordsUpdate;
  final TabController? tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const ManualLatLonTab({
    super.key,
    required this.formKey,
    required this.onCoordsUpdate,
    this.tabController,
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
    bool isManualOrGps = widget.currentLocationSource == 'Manual Coords' || widget.currentLocationSource == 'GPS Coords';
    bool hasCoords = widget.currentLat != null && widget.currentLon != null && isManualOrGps;
    
    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingLg),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: hasCoords ? AppColors.success.withValues(alpha: 0.3) : AppColors.textTertiary.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingSm),
            decoration: BoxDecoration(
              gradient: hasCoords ? AppColors.primaryGradient : null,
              color: hasCoords ? null : AppColors.textTertiary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Icon(
              hasCoords ? Icons.check_circle : Icons.edit_location,
              color: hasCoords ? AppColors.textOnPrimary : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasCoords ? 'Coordinates Set' : 'Enter Coordinates',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: hasCoords ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
                if (hasCoords) ...[
                  const SizedBox(height: AppTheme.spacingXs),
                  Text(
                    'Lat: ${widget.currentLat!.toStringAsFixed(4)}, Lon: ${widget.currentLon!.toStringAsFixed(4)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey, // Used for manual field validation
      child: Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingLg),
        child: Column(
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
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
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingSm),
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: const Icon(
                      Icons.pin_drop,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Text(
                      'Manually enter precise latitude and longitude coordinates',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppTheme.spacingLg),
            
            // Latitude Field
            TextFormField(
              controller: _latController,
              decoration: InputDecoration(
                labelText: 'Latitude',
                hintText: 'e.g., 40.7128',
                prefixIcon: const Icon(Icons.north),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide(color: AppColors.textTertiary.withValues(alpha: 0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTextStyles.bodyLarge,
              onChanged: (value) => _handleCoordChange(),
              validator: (value) {
                final val = double.tryParse(value ?? '');
                if (val == null || val < -90 || val > 90) { return 'Enter valid Lat (-90 to 90)'; }
                return null;
              },
              inputFormatters: [ FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')), ],
            ),
            
            const SizedBox(height: AppTheme.spacingMd),
            
            // Longitude Field
            TextFormField(
              controller: _lonController,
              decoration: InputDecoration(
                labelText: 'Longitude',
                hintText: 'e.g., -74.0060',
                prefixIcon: const Icon(Icons.east),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide(color: AppColors.textTertiary.withValues(alpha: 0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(color: AppColors.error),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppTextStyles.bodyLarge,
              onChanged: (value) => _handleCoordChange(),
              validator: (value) {
                final val = double.tryParse(value ?? '');
                if (val == null || val < -180 || val > 180) { return 'Enter valid Lon (-180 to 180)'; }
                return null;
              },
              inputFormatters: [ FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')), ],
            ),
            
            // Status Display
            _buildCurrentLocationDisplay(),
          ],
        ),
      ),
    );
  }
}