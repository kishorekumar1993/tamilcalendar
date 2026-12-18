import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../shared/widgets/compact_date_bar.dart';
import '../../../shared/widgets/premium_card.dart';

/// Screen 5: Muhurtham and Timings clearly differentiating auspicious
/// (Abhijit, Brahma Muhurtham) and inauspicious (Rahu Kalam, Yamagandam, Kuligai) periods.
class MuhurthamScreen extends ConsumerWidget {
  const MuhurthamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final dailyAsync = ref.watch(dailyPanchangamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auspiciousColor =
        isDark ? AppTheme.auspiciousDark : AppTheme.auspiciousLight;
    final inauspiciousColor =
        isDark ? AppTheme.inauspiciousDark : AppTheme.inauspiciousLight;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.muhurthamTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? const Color(0xFFFFE4B5)
                        : const Color(0xFF6B0F17),
                  ),
            ),
            Text(
              strings.muhurthamSubtitle,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
      body: dailyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (panchangam) {
          if (panchangam == null) {
            return Center(child: Text(strings.noDataForDate));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              CompactDateBar(panchangam: panchangam),
              const SizedBox(height: 18),
              _SectionHeader(
                title: strings.auspicious,
                color: auspiciousColor,
                icon: Icons.verified_rounded,
              ),
              const SizedBox(height: 10),
              _MuhurthamSlotCard(
                title: strings.brahmaMuhurtham,
                subtitle: strings.isTamil
                    ? 'தியானம் மற்றும் வழிபாட்டிற்கு உகந்த நேரம்'
                    : 'Ideal early morning period for meditation & prayers',
                timeRange: DateTimeUtils.formatTimeRange(
                  panchangam.brahmaMuhurthamStart,
                  panchangam.brahmaMuhurthamEnd,
                ),
                accentColor: auspiciousColor,
                icon: Icons.wb_twilight_rounded,
              ),
              const SizedBox(height: 10),
              _MuhurthamSlotCard(
                title: strings.abhijitMuhurtham,
                subtitle: strings.isTamil
                    ? 'நற்காரியங்கள் தொடங்க சிறந்த நண்பகல் நேரம்'
                    : 'Midday auspicious window for starting new tasks',
                timeRange: DateTimeUtils.formatTimeRange(
                  panchangam.abhijitStart,
                  panchangam.abhijitEnd,
                ),
                accentColor: auspiciousColor,
                icon: Icons.wb_sunny_rounded,
              ),
              const SizedBox(height: 22),
              _SectionHeader(
                title: strings.inauspicious,
                color: inauspiciousColor,
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 10),
              _MuhurthamSlotCard(
                title: strings.rahuKalam,
                subtitle: strings.isTamil
                    ? 'புதிய முயற்சிகள் தவிர்க்க வேண்டிய நேரம்'
                    : 'Avoid starting new ventures during this window',
                timeRange: DateTimeUtils.formatTimeRange(
                  panchangam.rahuKalamStart,
                  panchangam.rahuKalamEnd,
                ),
                accentColor: inauspiciousColor,
                icon: Icons.block_rounded,
              ),
              const SizedBox(height: 10),
              _MuhurthamSlotCard(
                title: strings.yamagandam,
                subtitle: strings.isTamil
                    ? 'முக்கிய பயணங்கள் & சுப காரியங்கள் தவிர்க்கவும்'
                    : 'Inauspicious period; avoid auspicious beginnings',
                timeRange: DateTimeUtils.formatTimeRange(
                  panchangam.yamagandamStart,
                  panchangam.yamagandamEnd,
                ),
                accentColor: inauspiciousColor,
                icon: Icons.do_not_disturb_on_rounded,
              ),
              const SizedBox(height: 10),
              _MuhurthamSlotCard(
                title: strings.kuligai,
                subtitle: strings.isTamil ? 'குளிகை காலம்' : 'Kuligai period',
                timeRange: DateTimeUtils.formatTimeRange(
                  panchangam.kuligaiStart,
                  panchangam.kuligaiEnd,
                ),
                accentColor: inauspiciousColor,
                icon: Icons.schedule_rounded,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.color,
    required this.icon,
  });

  final String title;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
        ),
      ],
    );
  }
}

class _MuhurthamSlotCard extends StatelessWidget {
  const _MuhurthamSlotCard({
    required this.title,
    required this.subtitle,
    required this.timeRange,
    required this.accentColor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String timeRange;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      accentBorderColor: accentColor.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            color: accentColor,
            size: 42,
            iconSize: 21,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              timeRange,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
