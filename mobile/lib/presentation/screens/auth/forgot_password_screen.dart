import 'package:flutter/material.dart'
import 'package:flutter_riverpod/flutter_riverpod.dart'
import 'package:go_router/go_router.dart'
import 'package:roomverse_ai/core/theme/app_theme.dart'
import 'package:roomverse_ai/presentation/providers/auth_provider.dart'
import 'package:roomverse_ai/presentation/widgets/auth/auth_text_field.dart'
import 'package:roomverse_ai/presentation/widgets/auth/social_login_buttons.dart'
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart'
import 'package:roomverse_ai/presentation/widgets/common/loading_overlay.dart'

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key})

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState()
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>()
  final _emailController = TextEditingController()
  
  late AnimationController _animationController
  late Animation<double> _fadeAnimation
  late Animation<Offset> _slideAnimation
  
  bool _emailSent = false

  @override
  void initState() {
    super.initState()
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    )
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ))

    _animationController.forward()
  }

  @override
  void dispose() {
    _animationController.dispose()
    _emailController.dispose()
    super.dispose()
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    final authState = ref.watch(authProvider)

    return LoadingOverlay(
      isLoading: authState.isLoading,
      message: _emailSent ? 'Sending reset link...' : 'Checking email...',
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    
                    // Back button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    if (!_emailSent) ...[
                      // Reset Password Header
                      _buildHeader(theme),
                      
                      const SizedBox(height: 32),
                      
                      // Reset Form
                      _buildResetForm(theme),
                      
                      const SizedBox(height: 24),
                      
                      // Send Button
                      _buildSendButton(theme, authState),
                    ] else ...[
                      // Success State
                      _buildSuccessState(theme),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Back to login
                    _buildBackToLogin(theme),
                  ],
                ),
              ),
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
          child: Icon(
            _emailSent ? Icons.check_circle_outline : Icons.lock_reset_outlined,
            size: 40,
            color: Colors.white,
          ),
        ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        
        const SizedBox(height: 24),
        
        Text(
          _emailSent ? 'Email Sent!' : 'Reset Password',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 8),
        
        Text(
          _emailSent
              ? 'We\'ve sent a password reset link to your email'
              : 'Enter your email and we\'ll send you a link to reset your password',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
      ],
    )
  }

  Widget _buildResetForm(ThemeData theme) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'you@example.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email'
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Please enter a valid email'
                }
                return null
              },
            ),
          ],
        ),
      ),
    )
  }

  Widget _buildSendButton(ThemeData theme, AuthState authState) {
    return FilledButton(
      onPressed: authState.isLoading ? null : _handleSendReset,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        ),
      ),
      child: authState.isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              'Send Reset Link',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
    )
  }

  Widget _buildSuccessState(ThemeData theme) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 50,
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          
          const SizedBox(height: 24),
          
          Text(
            'Check Your Inbox',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Text(
            'We\'ve sent a password reset link to\n${_emailController.text}',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'The link will expire in 1 hour for security',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          OutlinedButton.icon(
            onPressed: () => setState(() => _emailSent = false),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Resend Email'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    )
  }

  Widget _buildBackToLogin(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Remember your password? ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: () => context.pop(),
          child: Text(
            'Sign In',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    )
  }

  void _handleSendReset() {
    if (_formKey.currentState!.validate()) {
      ref.read(authProvider.notifier).forgotPassword(_emailController.text.trim())
        .then((_) {
          if (mounted) {
            setState(() => _emailSent = true)
          }
        })
    }
  }
}