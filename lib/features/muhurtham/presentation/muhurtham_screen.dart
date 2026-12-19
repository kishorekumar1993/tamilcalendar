import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../shared/widgets/compact_date_bar.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

/// Screen 5: Complete Muhurtham, Nalla Neram, Gowri Nalla Neram, Shoolam,
/// Inauspicious Windows, and 9 Ceremony Guidance cards.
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
      appBar: HeritageSubAppBar(
        title: strings.muhurthamTitle,
        subtitle: strings.muhurthamSubtitle,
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
              const SizedBox(height: 16),
              SectionTitle(title: strings.auspicious),
              const SizedBox(height: 10),
              if (panchangam.nallaNeram.isNotEmpty) ...[
                _MuhurthamSlotCard(
                  title: strings.nallaNeram,
                  subtitle: strings.isTamil
                      ? 'தினசரி சுப காரியங்களுக்கு உகந்த நல்ல நேரம்'
                      : 'Traditional daily Nalla Neram windows',
                  timeRange: panchangam.nallaNeram
                      .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                      .join('\n'),
                  accentColor: auspiciousColor,
                  icon: Icons.check_circle_rounded,
                ),
                const SizedBox(height: 10),
              ],
              if (panchangam.gowriNallaNeram.isNotEmpty) ...[
                _MuhurthamSlotCard(
                  title: strings.gowriNallaNeram,
                  subtitle: panchangam.gowriNallaNeram
                      .map((s) => s.label ?? '')
                      .where((s) => s.isNotEmpty)
                      .toSet()
                      .join(' • '),
                  timeRange: panchangam.gowriNallaNeram
                      .take(3)
                      .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                      .join('\n'),
                  accentColor: auspiciousColor,
                  icon: Icons.verified_rounded,
                ),
                const SizedBox(height: 10),
              ],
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
              const SizedBox(height: 20),
              SectionTitle(title: strings.inauspicious),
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
              if (panchangam.durMuhurtham.isNotEmpty) ...[
                const SizedBox(height: 10),
                _MuhurthamSlotCard(
                  title: strings.durMuhurtham,
                  subtitle: strings.isTamil
                      ? 'துர்முகூர்த்தம்'
                      : 'Dur Muhurtham windows',
                  timeRange: panchangam.durMuhurtham
                      .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                      .join('\n'),
                  accentColor: inauspiciousColor,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
              if (panchangam.varjyam.isNotEmpty) ...[
                const SizedBox(height: 10),
                _MuhurthamSlotCard(
                  title: strings.varjyam,
                  subtitle: panchangam.varjyam.first.label ?? strings.varjyam,
                  timeRange: panchangam.varjyam
                      .map((s) => DateTimeUtils.formatTimeRange(s.start, s.end))
                      .join('\n'),
                  accentColor: inauspiciousColor,
                  icon: Icons.error_outline_rounded,
                ),
              ],
              if (panchangam.shoolamDirection != null) ...[
                const SizedBox(height: 14),
                PremiumCard(
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: Icons.explore_rounded,
                        color: Color(0xFF8B1E24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${strings.shoolam}: ${panchangam.shoolamDirection} • ${strings.isTamil ? 'பரிகாரம்' : 'Pariharam'}: ${panchangam.shoolamPariharam ?? ''}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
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
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1917) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? const Color(0xFF332B27)
              : const Color(0xFFEAE1D5).withValues(alpha: 0.85),
          width: 0.9,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF5C3D1E).withValues(alpha: 0.045),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    IconBadge(
                      icon: icon,
                      color: accentColor,
                      size: 40,
                      iconSize: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        timeRange,
                        textAlign: TextAlign.right,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
