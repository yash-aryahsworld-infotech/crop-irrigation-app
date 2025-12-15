import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Animated Tab Indicator with Gradient Background
class AnimatedTabIndicator extends Decoration {
  final double height;
  final double radius;
  final Gradient gradient;
  
  const AnimatedTabIndicator({
    this.height = 4.0,
    this.radius = 2.0,
    this.gradient = AppColors.primaryGradient,
  });
  
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _AnimatedTabIndicatorPainter(
      height: height,
      radius: radius,
      gradient: gradient,
      onChanged: onChanged,
    );
  }
}

class _AnimatedTabIndicatorPainter extends BoxPainter {
  final double height;
  final double radius;
  final Gradient gradient;
  
  _AnimatedTabIndicatorPainter({
    required this.height,
    required this.radius,
    required this.gradient,
    VoidCallback? onChanged,
  }) : super(onChanged);
  
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size size = configuration.size!;
    final Rect rect = Offset(
      offset.dx + (size.width - size.width * 0.7) / 2,
      size.height - height,
    ) & Size(size.width * 0.7, height);
    
    final Paint paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;
    
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    );
    
    // Add shadow/glow effect
    final Paint shadowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    
    canvas.drawRRect(rrect.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawRRect(rrect, paint);
  }
}
