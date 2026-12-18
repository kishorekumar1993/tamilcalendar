import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Card displaying Rahu Kalam, Yamagandam, Kuligai, and Abhijit Muhurtham
/// with pill badges and tabular time ranges.
class DailyTimingsCard extends StatelessWidget {
  const DailyTimingsCard({
    super.key,
    required this.panchangam,
    required this.strings,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auspiciousColor =
        isDark ? AppTheme.auspiciousDark : AppTheme.auspiciousLight;
    final inauspiciousColor =
        isDark ? AppTheme.inauspiciousDark : AppTheme.inauspiciousLight;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                strings.dailyTimings,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _TimingRow(
            label: strings.abhijitMuhurtham,
            range: DateTimeUtils.formatTimeRange(
              panchangam.abhijitStart,
              panchangam.abhijitEnd,
            ),
            badge: strings.auspicious,
            accentColor: auspiciousColor,
            highlight: true,
          ),
          const Divider(height: 18),
          _TimingRow(
            label: strings.rahuKalam,
            range: DateTimeUtils.formatTimeRange(
              panchangam.rahuKalamStart,
              panchangam.rahuKalamEnd,
            ),
            badge: strings.inauspicious,
            accentColor: inauspiciousColor,
          ),
          const SizedBox(height: 10),
          _TimingRow(
            label: strings.yamagandam,
            range: DateTimeUtils.formatTimeRange(
              panchangam.yamagandamStart,
              panchangam.yamagandamEnd,
            ),
            badge: strings.inauspicious,
            accentColor: inauspiciousColor,
          ),
          const SizedBox(height: 10),
          _TimingRow(
            label: strings.kuligai,
            range: DateTimeUtils.formatTimeRange(
              panchangam.kuligaiStart,
              panchangam.kuligaiEnd,
            ),
            badge: strings.inauspicious,
            accentColor: inauspiciousColor,
          ),
        ],
      ),
    );
  }
}

class _TimingRow extends StatelessWidget {
  const _TimingRow({
    required this.label,
    required this.range,
    required this.badge,
    required this.accentColor,
    this.highlight = false,
  });

  final String label;
  final String range;
  final String badge;
  final Color accentColor;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: highlight
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
          : const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: highlight
          ? BoxDecoration(
              color: accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  badge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              range,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: accentColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
