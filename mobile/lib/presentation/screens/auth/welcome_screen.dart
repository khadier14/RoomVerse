import 'package:flutter/material.dart'
import 'package:flutter_riverpod/flutter_riverpod.dart'
import 'package:go_router/go_router.dart'
import 'package:flutter_animate/flutter_animate.dart'
import 'package:roomverse_ai/core/theme/app_theme.dart'
import 'package:roomverse_ai/presentation/providers/auth_provider.dart'
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart'
import 'package:roomverse_ai/core/constants/app_constants.dart'

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key})

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState()
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController
  late Animation<double> _fadeAnimation
  late Animation<Offset> _slideAnimation
  late Animation<double> _scaleAnimation

  @override
  void initState() {
    super.initState()
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    )
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ))
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    )

    _animationController.forward()
  }

  @override
  void dispose() {
    _animationController.dispose()
    super.dispose()
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    final authState = ref.watch(authProvider)

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.surface,
                  theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
          
          // Decorative elements
          _buildDecorativeElements(theme),
          
          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.largePadding),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Logo & Title
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: _buildLogoSection(theme),
                      ),
                    ),
                  ),
                  
                  const Spacer(flex: 3),
                  
                  // Features
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildFeatures(theme),
                  ),
                  
                  const Spacer(flex: 2),
                  
                  // Action Buttons
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildActionButtons(theme, authState),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    )
  }

  Widget _buildDecorativeElements(ThemeData theme) {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.colorScheme.primary.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -150,
          left: -150,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.colorScheme.tertiary.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    )
  }

  Widget _buildLogoSection(ThemeData theme) {
    return Column(
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusXLarge),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: const Icon(
            Icons.home_outlined,
            size: 50,
            color: Colors.white,
          ),
        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
        
        const SizedBox(height: 32),
        
        // Title
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
          ).createShader(bounds),
          child: Text(
            'RoomVerse AI',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 40,
              color: Colors.white,
            ),
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 12),
        
        // Subtitle
        Text(
          'AI-Powered Interior Design',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 8),
        
        Text(
          'Scan. Design. Visualize. Share.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
      ],
    )
  }

  Widget _buildFeatures(ThemeData theme) {
    final features = [
      _Feature(
        icon: Icons.view_in_ar_rounded,
        title: 'AR Room Scanning',
        description: 'Scan any room in 30 seconds with LiDAR precision',
      ),
      _Feature(
        icon: Icons.auto_awesome_rounded,
        title: 'AI Design Generator',
        description: 'Get personalized designs in 15+ styles instantly',
      ),
      _Feature(
        icon: Icons.palette_outlined,
        title: 'Real-time Visualization',
        description: 'Preview paints, wallpapers & furniture in AR',
      ),
      _Feature(
        icon: Icons.share_outlined,
        title: 'Social Community',
        description: 'Share designs, join challenges, get inspired',
      ),
    ]

    return Column(
      children: features.asMap().entries.map((entry) {
        final index = entry.key
        final feature = entry.value
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _FeatureCard(feature: feature)
              .animate(delay: Duration(milliseconds: 100 * index))
              .fadeIn()
              .slideX(begin: index % 2 == 0 ? -0.2 : 0.2),
        )
      }).toList(),
    )
  }

  Widget _buildActionButtons(ThemeData theme, AuthState authState) {
    return Column(
      children: [
        // Get Started Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: authState.isLoading
                ? null
                : () => context.go('/register'),
            icon: const Icon(Icons.rocket_launch_rounded),
            label: Text(
              'Get Started Free',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              ),
              elevation: 0,
            ),
          ),
        ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 16),
        
        // Sign In Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: authState.isLoading
                ? null
                : () => context.go('/login'),
            icon: const Icon(Icons.login_rounded),
            label: Text(
              'Sign In',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
              side: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              ),
            ),
          ),
        ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 24),
        
        // Guest Mode
        TextButton.icon(
          onPressed: authState.isLoading
              ? null
              : () => ref.read(authProvider.notifier).signInAsGuest().then((_) => context.go('/home')),
          icon: const Icon(Icons.person_outline_rounded, size: 20),
          label: Text(
            'Continue as Guest',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
      ],
    )
  }
}

class _Feature {
  final IconData icon
  final String title
  final String description

  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
  })
}

class _FeatureCard extends StatelessWidget {
  final _Feature feature

  const _FeatureCard({required this.feature})

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context)
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            ),
            child: Icon(
              feature.icon,
              size: 28,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
  }
}