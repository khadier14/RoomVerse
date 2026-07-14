import 'dart:async'

import 'package:flutter/material.dart'
import 'package:flutter_riverpod/flutter_riverpod.dart'
import 'package:go_router/go_router.dart'
import 'package:roomverse_ai/core/theme/app_theme.dart'
import 'package:roomverse_ai/presentation/providers/auth_provider.dart'
import 'package:roomverse_ai/presentation/widgets/auth/otp_input_field.dart'
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart'
import 'package:roomverse_ai/presentation/widgets/common/loading_overlay.dart'

class VerifyOtpScreen extends ConsumerStatefulWidget {
  final String email
  final String type // 'email', 'phone', '2fa'

  const VerifyOtpScreen({
    super.key,
    required this.email,
    this.type = 'email',
  })

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState()
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _otpController = TextEditingController()
  final _formKey = GlobalKey<FormState>()
  
  Timer? _resendTimer
  int _resendSeconds = 60
  bool _canResend = false
  bool _isAutoVerifying = false

  @override
  void initState() {
    super.initState()
    _startResendTimer()
    _otpController.addListener(_onOtpChanged)
  }

  @override
  void dispose() {
    _resendTimer?.cancel()
    _otpController.removeListener(_onOtpChanged)
    _otpController.dispose()
    super.dispose()
  }

  void _startResendTimer() {
    _resendSeconds = 60
    _canResend = false
    _resendTimer?.cancel()
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel()
        return
      }
      setState(() {
        if (_resendSeconds > 0) {
          _resendSeconds--
        } else {
          _canResend = true
          timer.cancel()
        }
      })
    })
  }

  void _onOtpChanged() {
    if (_otpController.text.length == 6 && !_isAutoVerifying) {
      _isAutoVerifying = true
      _verifyOtp()
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    final authState = ref.watch(authProvider)

    return LoadingOverlay(
      isLoading: authState.isLoading,
      message: 'Verifying...',
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => context.pop(),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Header
                _buildHeader(theme),
                
                const SizedBox(height: 32),
                
                // OTP Input
                _buildOtpInput(theme, authState),
                
                const SizedBox(height: 24),
                
                // Resend timer
                _buildResendSection(theme),
                
                const Spacer(),
                
                // Help text
                _buildHelpText(theme),
              ],
            ),
          ),
        ),
      ),
    )
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusXLarge),
          ),
          child: const Icon(
            Icons.verified_outlined,
            size: 40,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 24),
        
        Text(
          'Verify Your ${widget.type == 'phone' ? 'Phone' : 'Email'}',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 8),
        
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            children: [
              const TextSpan(text: 'We sent a 6-digit code to '),
              TextSpan(
                text: _maskEmail(widget.email),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    )
  }

  Widget _buildOtpInput(ThemeData theme, AuthState authState) {
    return Form(
      key: _formKey,
      child: OtpInputField(
        controller: _otpController,
        length: 6,
        onCompleted: (value) => _verifyOtp(),
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 8,
          color: theme.colorScheme.onSurface,
        ),
        fieldStyle: OtpFieldStyle(
          borderColor: theme.colorScheme.outlineVariant,
          focusedBorderColor: theme.colorScheme.primary,
          errorBorderColor: theme.colorScheme.error,
          filledColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: AppTheme.borderRadiusMedium,
        ),
      ),
    )
  }

  Widget _buildResendSection(ThemeData theme) {
    return Column(
      children: [
        if (!_canResend)
          Text(
            'Resend code in ${_resendSeconds}s',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          TextButton(
            onPressed: _resendOtp,
            child: Text(
              'Resend Code',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    )
  }

  Widget _buildHelpText(ThemeData theme) {
    return Text(
      'Didn\'t receive the code? Check your spam folder or contact support.',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      textAlign: TextAlign.center,
    )
  }

  String _maskEmail(String email) {
    final parts = email.split('@')
    if (parts.length != 2) return email
    final name = parts[0]
    final domain = parts[1]
    final maskedName = name.length > 3 
        ? '${name.substring(0, 2)}${'*' * (name.length - 2)}'
        : '${name[0]}${'*' * (name.length - 1)}'
    return '$maskedName@$domain'
  }

  Future<void> _verifyOtp() async {
    await ref.read(authProvider.notifier).verifyOtp(
      email: widget.email,
      otp: _otpController.text,
      type: widget.type,
    )
    
    if (mounted && ref.read(authProvider).status == AuthStatus.authenticated) {
      context.go('/home')
    }
  }

  void _resendOtp() {
    ref.read(authProvider.notifier).sendOTP(widget.email, widget.type)
    _startResendTimer()
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Verification code resent'),
        behavior: SnackBarBehavior.floating,
      ),
    )
  }
}