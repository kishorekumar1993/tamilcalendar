import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Card displaying Sunrise, Sunset, Moonrise, and Moonset times.
class CelestialTimingsCard extends StatelessWidget {
  const CelestialTimingsCard({
    super.key,
    required this.panchangam,
    required this.strings,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wb_twilight_rounded, size: 18, color: cs.secondary),
              const SizedBox(width: 8),
              Text(
                strings.celestialTimings,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CelestialTile(
                  icon: Icons.wb_sunny_rounded,
                  iconColor: const Color(0xFFD98218),
                  label: strings.sunrise,
                  time: DateTimeUtils.formatTime(panchangam.sunrise),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CelestialTile(
                  icon: Icons.wb_twilight_rounded,
                  iconColor: cs.primary,
                  label: strings.sunset,
                  time: DateTimeUtils.formatTime(panchangam.sunset),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _CelestialTile(
                  icon: Icons.nightlight_round,
                  iconColor: const Color(0xFF4A55A2),
                  label: strings.moonrise,
                  time: DateTimeUtils.formatTime(panchangam.moonrise),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CelestialTile(
                  icon: Icons.bedtime_off_rounded,
                  iconColor: cs.onSurfaceVariant,
                  label: strings.moonset,
                  time: DateTimeUtils.formatTime(panchangam.moonset),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CelestialTile extends StatelessWidget {
  const _CelestialTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.time,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            color: iconColor,
            size: 34,
            iconSize: 17,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
