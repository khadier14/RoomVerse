import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class RoomInfoPanel extends ConsumerWidget {
  final Room room;

  const RoomInfoPanel({super.key, required this.room});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return GlassCard(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                ),
                child: Icon(
                  _getRoomTypeIcon(room.type),
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      room.type.displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _QualityBadge(quality: room.scanQuality),
            ],
          ),

          const SizedBox(height: 16),

          // Dimensions
          _buildDimensionRow(theme),

          const SizedBox(height: 16),

          // Features
          _buildFeaturesRow(theme),

          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Design'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.view_in_ar_outlined),
                  label: const Text('View in AR'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionRow(ThemeData theme) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _DimensionChip(
          icon: Icons.straighten_outlined,
          label: 'Width',
          value: '${room.width.toStringAsFixed(1)} m',
          color: theme.colorScheme.primary,
        ),
        _DimensionChip(
          icon: Icons.height_outlined,
          label: 'Length',
          value: '${room.length.toStringAsFixed(1)} m',
          color: theme.colorScheme.tertiary,
        ),
        _DimensionChip(
          icon: Icons.height_outlined,
          label: 'Height',
          value: '${room.height.toStringAsFixed(1)} m',
          color: theme.colorScheme.secondary,
        ),
        _DimensionChip(
          icon: Icons.square_foot_outlined,
          label: 'Area',
          value: '${room.area.toStringAsFixed(1)} m²',
          color: theme.colorScheme.primary,
        ),
        _DimensionChip(
          icon: Icons.architecture_outlined,
          label: 'Volume',
          value: '${room.volume.toStringAsFixed(1)} m³',
          color: theme.colorScheme.tertiary,
        ),
      ],
    );
  }

  Widget _buildFeaturesRow(ThemeData theme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (room.hasWindows)
          _FeatureChip(
            icon: Icons.window_outlined,
            label: '${room.windows.length} Windows',
            color: Colors.lightBlue,
          ),
        if (room.hasDoors)
          _FeatureChip(
            icon: Icons.door_front_door_outlined,
            label: '${room.doors.length} Doors',
            color: Colors.brown,
          ),
        if (room.detectedObjects.isNotEmpty)
          _FeatureChip(
            icon: Icons.chair_outlined,
            label: '${room.detectedObjects.length} Objects',
            color: theme.colorScheme.primary,
          ),
        if (room.hasLighting)
          _FeatureChip(
            icon: Icons.light_outlined,
            label: 'Lighting Data',
            color: Colors.amber,
          ),
      ],
    );
  }

  IconData _getRoomTypeIcon(RoomType type) {
    switch (type) {
      case RoomType.livingRoom: return Icons.weekend_outlined;
      case RoomType.bedroom: return Icons.bed_outlined;
      case RoomType.kitchen: return Icons.kitchen_outlined;
      case RoomType.bathroom: return Icons.bathtub_outlined;
      case RoomType.diningRoom: return Icons.restaurant_outlined;
      case RoomType.office: return Icons.desk_outlined;
      case RoomType.gamingRoom: return Icons.sports_esports_outlined;
      case RoomType.kidsRoom: return Icons.child_care_outlined;
      case RoomType.balcony: return Icons.balcony_outlined;
      case RoomType.hallway: return Icons.meeting_room_outlined;
      case RoomType.entryway: return Icons.door_front_door_outlined;
      default: return Icons.home_outlined;
    }
  }
}

class _QualityBadge extends StatelessWidget {
  final double quality;

  const _QualityBadge({required this.quality});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String label;
    Color color;
    IconData icon;

    if (quality >= 0.8) {
      label = 'Excellent';
      color = Colors.green;
      icon = Icons.star_rounded;
    } else if (quality >= 0.6) {
      label = 'Good';
      color = Colors.orange;
      icon = Icons.star_half_rounded;
    } else {
      label = 'Fair';
      color = Colors.red;
      icon = Icons.star_border_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircular),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DimensionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DimensionChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircular),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}