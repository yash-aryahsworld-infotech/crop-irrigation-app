import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_text_styles.dart';

class SidebarNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onIndexChanged;

  const SidebarNavigation({
    super.key,
    required this.selectedIndex,
    required this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width >= 600;

    return Container(
      width: isWideScreen ? 240 : 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // App Branding
          Container(
            padding: EdgeInsets.symmetric(
              vertical: AppTheme.spacingXl,
              horizontal: isWideScreen ? AppTheme.spacingLg : AppTheme.spacingSm,
            ),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.water_drop,
                  size: isWideScreen ? 40 : 32,
                  color: Colors.white,
                ),
                if (isWideScreen) ...[
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    'Smart\nIrrigation',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spacingLg),

          // Navigation Items
          _NavItem(
            icon: Icons.location_city,
            label: 'City',
            isSelected: selectedIndex == 0,
            onTap: () => onIndexChanged(0),
            isWideScreen: isWideScreen,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          _NavItem(
            icon: Icons.gps_fixed,
            label: 'GPS',
            isSelected: selectedIndex == 1,
            onTap: () => onIndexChanged(1),
            isWideScreen: isWideScreen,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          _NavItem(
            icon: Icons.pin_drop,
            label: 'Manual',
            isSelected: selectedIndex == 2,
            onTap: () => onIndexChanged(2),
            isWideScreen: isWideScreen,
          ),

          const Spacer(),

          // Version or Info
          if (isWideScreen)
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Text(
                'v1.0.0',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isWideScreen;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isWideScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isWideScreen ? AppTheme.spacingMd : AppTheme.spacingXs,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isWideScreen ? AppTheme.spacingMd : AppTheme.spacingSm,
              horizontal: isWideScreen ? AppTheme.spacingMd : AppTheme.spacingXs,
            ),
            decoration: BoxDecoration(
              gradient: isSelected ? AppColors.primaryGradient : null,
              color: isSelected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: isWideScreen ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  size: 24,
                ),
                if (isWideScreen) ...[
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
