import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/daily_panchangam_model.dart';
import '../../../data/models/timeline_event_model.dart';
import '../../../shared/widgets/compact_date_bar.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';
import '../../home/presentation/widgets/celestial_timings_card.dart';
import '../../home/presentation/widgets/daily_timings_card.dart';

/// Screen 2: Detailed Panchangam with planetary/rasi summary and timeline-style
/// transitions for Tithi, Nakshatram, Nakshatra Pada, Yogam, Karana, and Moon Rasi.
class DetailedPanchangamScreen extends ConsumerWidget {
  const DetailedPanchangamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final dailyAsync = ref.watch(dailyPanchangamProvider);

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/panchangam',
            title: strings.panchangamTitle,
            subtitle: strings.panchangamSubtitle,
            icon: Icons.auto_stories_rounded,
            trailingAction: IconButton(
              tooltip: strings.muhurthamTab,
              icon: const Icon(Icons.schedule_rounded),
              onPressed: () => context.push('/muhurtham'),
            ),
          ),
          Expanded(
            child: dailyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => AsyncErrorView(
                message: strings.isTamil
                    ? 'முழு பஞ்சாங்கம் தரவை ஏற்ற முடியவில்லை.'
                    : 'Could not load detailed Panchangam.',
                onRetry: () => ref.invalidate(dailyPanchangamProvider),
              ),
              data: (panchangam) {
                if (panchangam == null) {
                  return Center(child: Text(strings.noDataForDate));
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    CompactDateBar(panchangam: panchangam),
                    const SizedBox(height: 14),
                    _PlanetarySummaryCard(
                        panchangam: panchangam, strings: strings),
                    const SizedBox(height: 14),
                    CelestialTimingsCard(
                        panchangam: panchangam, strings: strings),
                    const SizedBox(height: 14),
                    DailyTimingsCard(panchangam: panchangam, strings: strings),
                    const SizedBox(height: 18),
                    _TransitionsTimelineSection(
                      events: panchangam.timelineEvents,
                      strings: strings,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanetarySummaryCard extends StatelessWidget {
  const _PlanetarySummaryCard({
    required this.panchangam,
    required this.strings,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rows = [
      (strings.moonRasi, panchangam.moonRasiName, Icons.nightlight_round),
      (strings.sunRasi, panchangam.sunRasiName, Icons.wb_sunny_rounded),
      (strings.amirthadiYogam, panchangam.amirthadiYogam, Icons.spa_rounded),
      (
        strings.chandrashtamam,
        panchangam.chandrashtamaRasiName,
        Icons.shield_moon_rounded
      ),
      (
        strings.brahmaMuhurtham,
        DateTimeUtils.formatTimeRange(
          panchangam.brahmaMuhurthamStart,
          panchangam.brahmaMuhurthamEnd,
        ),
        Icons.wb_twilight_rounded
      ),
    ];

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18, color: cs.secondary),
              const SizedBox(width: 8),
              Text(
                strings.planetarySummary,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(rows.length, (i) {
            final entry = rows[i];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: entry.$3,
                        color: cs.primary,
                        size: 30,
                        iconSize: 15,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.$1,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          entry.$2,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < rows.length - 1) const Divider(height: 4),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _TransitionsTimelineSection extends StatelessWidget {
  const _TransitionsTimelineSection({
    required this.events,
    required this.strings,
  });

  final List<TimelineEventModel> events;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = <String, (String, IconData)>{
      'tithi': (strings.tithi, Icons.brightness_3_rounded),
      'nakshatram': (strings.nakshatram, Icons.stars_rounded),
      'nakshatra_pada': (strings.nakshatraPada, Icons.grid_view_rounded),
      'yogam': (strings.yogam, Icons.spa_rounded),
      'karanam': (strings.karanam, Icons.timelapse_rounded),
      'moon_rasi': (strings.moonRasi, Icons.nightlight_round),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Text(
            strings.transitionsTimeline,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...groups.entries.map((group) {
          final items =
              events.where((e) => e.elementType == group.key).toList();
          if (items.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TimelineGroupCard(
              title: group.value.$1,
              icon: group.value.$2,
              items: items,
            ),
          );
        }),
      ],
    );
  }
}

class _TimelineGroupCard extends StatelessWidget {
  const _TimelineGroupCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<TimelineEventModel> items;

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
              IconBadge(icon: icon, color: cs.primary, size: 30, iconSize: 16),
              const SizedBox(width: 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(items.length, (i) {
            final ev = items[i];
            final isLast = i == items.length - 1;
            final label =
                ev.paksha != null ? '${ev.name} (${ev.paksha})' : ev.name;
            final range = DateTimeUtils.formatTimeRange(
              ev.actualStartsAt,
              ev.actualEndsAt ?? ev.endsAt,
            );

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 22,
                    child: Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: i == 0 ? cs.primary : cs.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: cs.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              range,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
