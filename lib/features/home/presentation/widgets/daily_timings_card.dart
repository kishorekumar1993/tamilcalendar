import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Unified card displaying auspicious timings (Brahma Muhurtham, Abhijit),
/// inauspicious timings (Rahu Kalam, Yamagandam, Kuligai), and Moonrise/Moonset.
class DailyTimingsCard extends StatelessWidget {
  const DailyTimingsCard({
    super.key,
    required this.panchangam,
    required this.strings,
    this.showMoonTimings = false,
    this.compact = false,
    this.onViewAllMuhurtham,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;
  final bool showMoonTimings;
  final bool compact;
  final VoidCallback? onViewAllMuhurtham;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final auspiciousColor =
        isDark ? AppTheme.auspiciousDark : AppTheme.auspiciousLight;
    final inauspiciousColor =
        isDark ? AppTheme.inauspiciousDark : AppTheme.inauspiciousLight;
    final now = DateTime.now();
    final isToday = panchangam.date == DateTimeUtils.toIsoDate(now);

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.dailyTimings,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (onViewAllMuhurtham != null)
                InkWell(
                  onTap: onViewAllMuhurtham,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.muhurthamTab,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: cs.primary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (panchangam.nallaNeram.isNotEmpty) ...[
            _TimingRow(
              label: strings.nallaNeram,
              range: panchangam.nallaNeram
                  .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                  .join('\n'),
              badge: strings.auspicious,
              accentColor: auspiciousColor,
              highlight: true,
              isLive: isToday &&
                  panchangam.nallaNeram.any(
                    (s) => DateTimeUtils.isWithinWindow(now, s.start, s.end),
                  ),
            ),
            const SizedBox(height: 8),
          ],
          if (!compact && panchangam.gowriNallaNeram.isNotEmpty) ...[
            _TimingRow(
              label: strings.gowriNallaNeram,
              range: panchangam.gowriNallaNeram
                  .take(2)
                  .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                  .join('\n'),
              badge: strings.auspicious,
              accentColor: auspiciousColor,
              isLive: isToday &&
                  panchangam.gowriNallaNeram.any(
                    (s) => DateTimeUtils.isWithinWindow(now, s.start, s.end),
                  ),
            ),
            const SizedBox(height: 8),
          ],
          if (!compact) ...[
            _TimingRow(
              label: strings.abhijitMuhurtham,
              range: DateTimeUtils.formatTimeRange(
                panchangam.abhijitStart,
                panchangam.abhijitEnd,
              ),
              badge: strings.auspicious,
              accentColor: auspiciousColor,
              highlight: true,
              isLive: isToday &&
                  DateTimeUtils.isWithinWindow(
                    now,
                    panchangam.abhijitStart,
                    panchangam.abhijitEnd,
                  ),
            ),
            const SizedBox(height: 8),
            _TimingRow(
              label: strings.brahmaMuhurtham,
              range: DateTimeUtils.formatTimeRange(
                panchangam.brahmaMuhurthamStart,
                panchangam.brahmaMuhurthamEnd,
              ),
              badge: strings.auspicious,
              accentColor: auspiciousColor,
              isLive: isToday &&
                  DateTimeUtils.isWithinWindow(
                    now,
                    panchangam.brahmaMuhurthamStart,
                    panchangam.brahmaMuhurthamEnd,
                  ),
            ),
          ],
          const Divider(height: 18),
          _TimingRow(
            label: strings.rahuKalam,
            range: DateTimeUtils.formatTimeRange(
              panchangam.rahuKalamStart,
              panchangam.rahuKalamEnd,
            ),
            badge: strings.inauspicious,
            accentColor: inauspiciousColor,
            isLive: isToday &&
                DateTimeUtils.isWithinWindow(
                  now,
                  panchangam.rahuKalamStart,
                  panchangam.rahuKalamEnd,
                ),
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
            isLive: isToday &&
                DateTimeUtils.isWithinWindow(
                  now,
                  panchangam.yamagandamStart,
                  panchangam.yamagandamEnd,
                ),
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
            isLive: isToday &&
                DateTimeUtils.isWithinWindow(
                  now,
                  panchangam.kuligaiStart,
                  panchangam.kuligaiEnd,
                ),
          ),
          if (!compact && panchangam.durMuhurtham.isNotEmpty) ...[
            const SizedBox(height: 10),
            _TimingRow(
              label: strings.durMuhurtham,
              range: panchangam.durMuhurtham
                  .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                  .join('\n'),
              badge: strings.inauspicious,
              accentColor: inauspiciousColor,
              isLive: isToday &&
                  panchangam.durMuhurtham.any(
                    (s) => DateTimeUtils.isWithinWindow(now, s.start, s.end),
                  ),
            ),
          ],
          if (!compact && panchangam.varjyam.isNotEmpty) ...[
            const SizedBox(height: 10),
            _TimingRow(
              label: strings.varjyam,
              range: panchangam.varjyam
                  .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                  .join('\n'),
              badge: strings.inauspicious,
              accentColor: inauspiciousColor,
              isLive: isToday &&
                  panchangam.varjyam.any(
                    (s) => DateTimeUtils.isWithinWindow(now, s.start, s.end),
                  ),
            ),
          ],
          if (showMoonTimings) ...[
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MoonMiniTile(
                    icon: Icons.nightlight_round,
                    label: strings.moonrise,
                    time: DateTimeUtils.formatTime(panchangam.moonrise),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MoonMiniTile(
                    icon: Icons.bedtime_off_rounded,
                    label: strings.moonset,
                    time: DateTimeUtils.formatTime(panchangam.moonset),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MoonMiniTile extends StatelessWidget {
  const _MoonMiniTile({
    required this.icon,
    required this.label,
    required this.time,
  });

  final IconData icon;
  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF4A55A2)),
          const SizedBox(width: 8),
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
                Text(
                  time,
                  style: theme.textTheme.labelMedium?.copyWith(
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

class _TimingRow extends StatelessWidget {
  const _TimingRow({
    required this.label,
    required this.range,
    required this.badge,
    required this.accentColor,
    this.highlight = false,
    this.isLive = false,
  });

  final String label;
  final String range;
  final String badge;
  final Color accentColor;
  final bool highlight;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showBox = highlight || isLive;

    return Container(
      padding: showBox
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
          : const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: showBox
          ? BoxDecoration(
              color: accentColor.withValues(alpha: isLive ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(12),
              border: isLive
                  ? Border.all(color: accentColor.withValues(alpha: 0.4))
                  : null,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isLive) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'LIVE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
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
