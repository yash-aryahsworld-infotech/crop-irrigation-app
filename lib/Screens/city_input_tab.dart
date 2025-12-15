import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';

class CityInputTab extends StatefulWidget {
  final TextEditingController cityController;
  final TabController? tabController;
  final double? currentLat;
  final double? currentLon;
  final String currentLocationSource;

  const CityInputTab({
    super.key,
    required this.cityController,
    this.tabController,
    required this.currentLat,
    required this.currentLon,
    required this.currentLocationSource,
  });

  @override
  State<CityInputTab> createState() => _CityInputTabState();
}

class _CityInputTabState extends State<CityInputTab> {
  // Use ValueNotifier to avoid rebuilding entire widget on text change
  late final ValueNotifier<String> _textNotifier;

  @override
  void initState() {
    super.initState();
    _textNotifier = ValueNotifier(widget.cityController.text);
    widget.cityController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.cityController.removeListener(_onTextChanged);
    _textNotifier.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // Only update the notifier, not the whole widget
    _textNotifier.value = widget.cityController.text;
  }

  Widget _buildCurrentLocationDisplay() {
    return ValueListenableBuilder<String>(
      valueListenable: _textNotifier,
      builder: (context, text, child) {
        final bool hasCity = text.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(top: AppTheme.spacingMd),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: hasCity
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.textTertiary.withValues(alpha: 0.2),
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
          Icon(
            hasCity ? Icons.check_circle : Icons.info_outline,
            color: hasCity
                ? AppColors.success
                : AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Text(
              hasCity
                  ? 'Ready: City "$text"'
                  : 'Enter a city name to continue',
              style: AppTextStyles.bodyMedium.copyWith(
                color: hasCity
                    ? AppColors.success
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(top: AppTheme.spacingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(AppTheme.radiusMd),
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
                    padding:
                        const EdgeInsets.all(AppTheme.spacingSm),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: const Icon(
                      Icons.location_city,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Text(
                      'Enter your city name for weather-based irrigation prediction',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spacingLg),

            // City Input Field with focus isolation
            Focus(
              descendantsAreFocusable: true,
              canRequestFocus: true,
              child: TextField(
                controller: widget.cityController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                enableInteractiveSelection: true,
                decoration: InputDecoration(
                labelText: 'City Name',
                hintText: 'e.g., Paris, Mumbai, New York',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: BorderSide(
                    color: AppColors.textTertiary
                        .withValues(alpha: 0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusMd),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              style: AppTextStyles.bodyLarge,
              ),
            ),

            const SizedBox(height: AppTheme.spacingMd),

            // Status Display
            _buildCurrentLocationDisplay(),
          ],
        ),
      ),
    );
  }
}
