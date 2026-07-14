import 'package:flutter/material.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class SocialLoginButtons extends StatelessWidget {
  final VoidCallback onGoogleLogin;
  final VoidCallback onAppleLogin;
  final bool isLoading;

  const SocialLoginButtons({
    super.key,
    required this.onGoogleLogin,
    required this.onAppleLogin,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Google Button
        _SocialButton(
          label: 'Continue with Google',
          icon: _googleIcon,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundColor: theme.colorScheme.onSurface,
          borderColor: theme.colorScheme.outlineVariant,
          onPressed: isLoading ? null : onGoogleLogin,
          isLoading: isLoading,
        ),
        
        const SizedBox(height: 12),
        
        // Apple Button
        _SocialButton(
          label: 'Continue with Apple',
          icon: Icons.apple_rounded,
          backgroundColor: theme.colorScheme.onSurface,
          foregroundColor: theme.colorScheme.surface,
          borderColor: theme.colorScheme.outlineVariant,
          onPressed: isLoading ? null : onAppleLogin,
          isLoading: isLoading,
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final VoidCallback? onPressed;
  final bool isLoading;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: foregroundColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: foregroundColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

Widget _googleIcon(BuildContext context) {
  return Image.asset(
    'assets/icons/google_icon.png',
    width: 22,
    height: 22,
    errorBuilder: (context, error, stackTrace) => Icon(
      Icons.g_mobiledata_rounded,
      size: 22,
      color: Theme.of(context).colorScheme.onSurface,
    ),
  );
}