import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/domain/entities/scan/scan_session.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class ScanInstructions extends ConsumerStatefulWidget {
  final VoidCallback onDismiss;
  final VoidCallback onStartScan;

  const ScanInstructions({
    super.key,
    required this.onDismiss,
    required this.onStartScan,
  });

  @override
  ConsumerState<ScanInstructions> createState() => _ScanInstructionsState();
}

class _ScanInstructionsState extends ConsumerState<ScanInstructions>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  
  int _currentStep = 0;
  Timer? _autoAdvanceTimer;

  final List<InstructionStep> _steps = [
    InstructionStep(
      title: 'Find Good Lighting',
      description: 'Well-lit rooms scan best. Open curtains, turn on lights.',
      icon: Icons.wb_sunny_outlined,
      color: Colors.amber,
      illustration: 'assets/illustrations/step_lighting.svg',
    ),
    InstructionStep(
      title: 'Start at the Center',
      description: 'Stand in the middle of the room. Point camera at the floor.',
      icon: Icons.center_focus_strong_outlined,
      color: Colors.blue,
      illustration: 'assets/illustrations/step_center.svg',
    ),
    InstructionStep(
      title: 'Move Slowly',
      description: 'Walk around the room slowly. Capture all walls, corners, and details.',
      icon: Icons.directions_walk_outlined,
      color: Colors.green,
      illustration: 'assets/illustrations/step_walk.svg',
    ),
    InstructionStep(
      title: 'Look Up & Down',
      description: 'Tilt phone up for ceiling, down for floor. Get close to windows and doors.',
      icon: Icons.rotate_90_degrees_ccw_outlined,
      color: Colors.orange,
      illustration: 'assets/illustrations/step_tilt.svg',
    ),
    InstructionStep(
      title: 'Complete the Loop',
      description: 'Return to your starting position. The app will process your scan.',
      icon: Icons.check_circle_outline,
      color: Colors.purple,
      illustration: 'assets/illustrations/step_complete.svg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));

    _slideController.forward();
    _fadeController.forward();
    _startAutoAdvance();
  }

  void _startAutoAdvance() {
    _autoAdvanceTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_currentStep < _steps.length - 1) {
        _nextStep();
      } else {
        timer.cancel();
      }
    });
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = _steps[_currentStep];

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Progress indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _steps.asMap().entries.map((entry) {
                    final index = entry.key;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: index == _currentStep ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? step.color
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Instruction card
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              step.color.withValues(alpha: 0.2),
                              step.color.withValues(alpha: 0.05),
                            ],
                          ),
                        ),
                        child: Icon(
                          step.icon,
                          size: 40,
                          color: step.color,
                        ),
                      ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

                      const SizedBox(height: 20),

                      // Title
                      Text(
                        step.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

                      const SizedBox(height: 8),

                      // Description
                      Text(
                        step.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

                      const SizedBox(height: 24),

                      // Navigation
                      Row(
                        children: [
                          if (_currentStep > 0)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _prevStep,
                                icon: const Icon(Icons.chevron_left_rounded),
                                label: const Text('Previous'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            )
                          else
                            const Expanded(child: SizedBox()),

                          const SizedBox(width: 12),

                          if (_currentStep < _steps.length - 1)
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _nextStep,
                                icon: const Icon(Icons.chevron_right_rounded),
                                label: const Text('Next'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: step.color,
                                ),
                              ),
                            )
                          else
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () {
                                  _autoAdvanceTimer?.cancel();
                                  widget.onDismiss();
                                  widget.onStartScan();
                                },
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Start Scanning'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: step.color,
                                ),
                              ),
                            ),
                        ],
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Dismiss button
                TextButton(
                  onPressed: () {
                    _autoAdvanceTimer?.cancel();
                    widget.onDismiss();
                  },
                  child: Text(
                    'Skip Instructions',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InstructionStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String illustration;

  const InstructionStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.illustration,
  });
}