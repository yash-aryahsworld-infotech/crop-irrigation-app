import 'package:flutter/material.dart';
import '../widgets/animated_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';


class GpsInputTab extends StatelessWidget {
  final VoidCallback onGetLocation;
  final bool isLocating;
  final TabController? tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const GpsInputTab({
    super.key,
    required this.onGetLocation,
    required this.isLocating,
    this.tabController,
    required this.currentLat,
    required this.currentLon,
    required this.currentLocationSource,
  });

  // Conditionally shows coordinates based on GPS state
  Widget _buildCurrentLocationDisplay() {
    bool hasCoords = currentLat != null && currentLon != null && currentLocationSource == 'GPS Coords';
    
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingSm),
                decoration: BoxDecoration(
                  gradient: hasCoords ? AppColors.primaryGradient : null,
                  color: hasCoords ? null : AppColors.textTertiary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Icon(
                  hasCoords ? Icons.check_circle : Icons.location_searching,
                  color: hasCoords ? AppColors.textOnPrimary : AppColors.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Text(
                hasCoords ? 'Location Acquired' : 'No GPS Location',
                style: AppTextStyles.labelLarge.copyWith(
                  color: hasCoords ? AppColors.success : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          // Coordinates sections (similar to manual tab)
          if (hasCoords) ...[
            const SizedBox(height: AppTheme.spacingMd),
            const Divider(height: 1),
            const SizedBox(height: AppTheme.spacingMd),
            
            // Latitude section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXs),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.north,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latitude',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentLat!.toStringAsFixed(6),
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingMd),
            
            // Longitude section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingXs),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.east,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Longitude',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentLon!.toStringAsFixed(6),
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                    gradient: AppColors.secondaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: const Icon(
                    Icons.gps_fixed,
                    color: AppColors.textOnPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Text(
                    'Use your device location for accurate field coordinates',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // GPS Button with pulsing animation when locating
          AnimatedButton(
            text: isLocating ? 'Fetching Location...' : 'Get Current Location',
            icon: Icons.my_location,
            onPressed: isLocating ? null : onGetLocation,
            isLoading: isLocating,
            gradient: AppColors.secondaryGradient,
            height: 56,
            width: double.infinity,
          ),
          
          // Status Display
          _buildCurrentLocationDisplay(),
        ],
      ),
    );
  }
}