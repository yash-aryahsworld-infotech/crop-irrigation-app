import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../widgets/glass_card.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';
import 'package:shimmer/shimmer.dart';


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
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingSm),
            decoration: BoxDecoration(
              gradient: isPrimary ? AppColors.primaryGradient : AppColors.secondaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(
              icon,
              color: AppColors.textOnPrimary,
              size: isPrimary ? 20 : 16,
            ),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXs),
                Text(
                  value,
                  style: isPrimary
                      ? AppTextStyles.h5.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        )
                      : AppTextStyles.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Column(
      children: [
        const SizedBox(height: AppTheme.spacingXl),
        Shimmer.fromColors(
          baseColor: AppColors.textTertiary.withValues(alpha: 0.3),
          highlightColor: AppColors.textTertiary.withValues(alpha: 0.1),
          child: Column(
            children: [
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        Text(
          'Analyzing weather data and calculating irrigation needs...',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildShimmerLoading();
    }
    
    if (apiError != null) {
      return Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacingXl),
        child: GlassCard(
          backgroundColor: AppColors.error.withValues(alpha: 0.1),
          borderColor: AppColors.error.withValues(alpha: 0.3),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: AppColors.textOnPrimary,
                  size: 32,
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'Operation Failed',
                style: AppTextStyles.h6.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                apiError!,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (predictionResult == null) {
      return Padding(
        padding: const EdgeInsets.only(top: AppTheme.spacing2Xl),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient.scale(0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Icon(
                Icons.water_drop_outlined,
                size: 64,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(
              'Ready to Predict',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Text(
              'Select a location method and enter field size\nto get intelligent irrigation recommendations',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    // Display Results with Premium Design
    return Column(
      children: [
        const SizedBox(height: AppTheme.spacingXl),
        
        // Success Icon
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            boxShadow: AppTheme.glowPrimary(0.4),
          ),
          child: const Icon(
            Icons.check_circle,
            color: AppColors.textOnPrimary,
            size: 32,
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingLg),
        
        Text(
          'Irrigation Prediction',
          style: AppTextStyles.h4.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingSm),
        
        Text(
          'AI-powered analysis complete',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingLg),
        
        // Main Result Card
        GlassCard(
          borderColor: AppColors.primary.withValues(alpha: 0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildResultRow(
                'Location',
                predictionResult!.weatherLocation,
                Icons.location_on,
              ),
              
              const Divider(height: AppTheme.spacingLg),
              
              _buildResultRow(
                'Weather Conditions',
                '${predictionResult!.weatherDescription} • ${predictionResult!.weatherTemp}',
                Icons.wb_sunny,
              ),
              
              const Divider(height: AppTheme.spacingLg),
              
              _buildResultRow(
                'Field Size',
                '${predictionResult!.fieldSize} m²',
                Icons.crop_square,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingMd),
        
        // Premium Water Requirement Card
        GlassCard(
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          borderColor: AppColors.primary.withValues(alpha: 0.4),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      boxShadow: AppTheme.glowPrimary(0.3),
                    ),
                    child: const Icon(
                      Icons.water_drop,
                      color: AppColors.textOnPrimary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Required Water',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingXs),
                        Text(
                          predictionResult!.requiredWater,
                          style: AppTextStyles.h4.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppTheme.spacingLg),
        
        // Reasoning Card
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingSm),
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: const Icon(
                      Icons.insights,
                      color: AppColors.textOnPrimary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Text(
                    'Analysis',
                    style: AppTextStyles.h6.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                predictionResult!.reasoning,
                style: AppTextStyles.bodyMedium.copyWith(
                  height: 1.6,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}