import 'package:flutter/material.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? color;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadows;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.color,
    this.blur = 20,
    this.opacity = 0.1,
    this.borderColor,
    this.borderWidth = 1,
    this.borderRadius,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = color ?? (isDark ? theme.colorScheme.surfaceContainer : theme.colorScheme.surface);
    final cardBorderColor = borderColor ?? theme.colorScheme.outlineVariant.withValues(alpha: 0.3);
    final cardShadows = shadows ?? [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ];

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(AppTheme.borderRadiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: cardColor.withValues(alpha: opacity),
              borderRadius: borderRadius ?? BorderRadius.circular(AppTheme.borderRadiusLarge),
              border: Border.all(color: cardBorderColor, width: borderWidth),
              boxShadow: cardShadows,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}