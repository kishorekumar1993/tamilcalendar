import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';
import 'widgets/daily_timings_card.dart';
import 'widgets/panchangam_elements_grid.dart';
import 'widgets/panchangam_hero_card.dart';
import 'widgets/upcoming_festivals_card.dart';

/// Screen 1: Clean, uncluttered Home Dashboard with HeritageHeader, Hero Card,
/// 6 Panchangam element cards, unified Daily Timings card, and Upcoming Festivals.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final strings = AppStrings(lang);
    final selectedDate = ref.watch(selectedDateProvider);
    final dailyAsync = ref.watch(dailyPanchangamProvider);
    final upcomingAsync = ref.watch(upcomingObservancesProvider);

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/home',
            title: strings.appTitle,
            subtitle: strings.appSubtitle,
            icon: Icons.spa_rounded,
          ),
          Expanded(
            child: dailyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Error loading Panchangam: $err',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (panchangam) {
                if (panchangam == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.event_busy_rounded, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            strings.noDataForDate,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: () => ref
                                .read(selectedDateProvider.notifier)
                                .goToToday(),
                            child: Text(strings.today),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    PanchangamHeroCard(
                      panchangam: panchangam,
                      selectedDate: selectedDate,
                      strings: strings,
                      onPreviousDay: () =>
                          ref.read(selectedDateProvider.notifier).previousDay(),
                      onNextDay: () =>
                          ref.read(selectedDateProvider.notifier).nextDay(),
                      onPickDate: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: AppConstants.minSupportedDate,
                          lastDate: AppConstants.maxSupportedDate,
                        );
                        if (picked != null) {
                          ref
                              .read(selectedDateProvider.notifier)
                              .setDate(picked);
                        }
                      },
                      onViewDetails: () => context.go('/panchangam'),
                    ),
                    const SizedBox(height: 18),
                    SectionTitle(
                      title: strings.isTamil
                          ? 'இன்றைய பஞ்சாங்கம்'
                          : "Today's Panchangam",
                    ),
                    const SizedBox(height: 10),
                    PanchangamElementsGrid(
                      panchangam: panchangam,
                      strings: strings,
                    ),
                    const SizedBox(height: 16),
                    DailyTimingsCard(
                      panchangam: panchangam,
                      strings: strings,
                      showMoonTimings: false,
                      compact: true,
                      onViewAllMuhurtham: () => context.push('/muhurtham'),
                    ),
                    const SizedBox(height: 14),
                    _SubhaMuhurthamBanner(strings: strings),
                    const SizedBox(height: 14),
                    upcomingAsync.whenOrNull(
                          data: (observances) => UpcomingFestivalsCard(
                            observances: observances,
                            strings: strings,
                            maxItems: 3,
                            onViewAll: () => context.go('/festivals'),
                            onSelectDate: (date) => ref
                                .read(selectedDateProvider.notifier)
                                .setDate(date),
                          ),
                        ) ??
                        const SizedBox.shrink(),
                    const SizedBox(height: 12),
                    const AdBannerSlot(placementName: 'home'),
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

class _SubhaMuhurthamBanner extends StatelessWidget {
  const _SubhaMuhurthamBanner({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: () => context.push('/subha-muhurtham'),
      borderRadius: BorderRadius.circular(18),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            IconBadge(
              icon: Icons.favorite_rounded,
              color: cs.primary,
              size: 40,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.isTamil
                        ? 'சுபமுகூர்த்தம் 2027'
                        : 'Subha Muhurtham 2027',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.isTamil
                        ? 'திருமணம் • கிரகப்பிரவேசம் • சுப நாட்கள்'
                        : 'Marriage • Housewarming • Auspicious Dates',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: cs.primary,
            ),
          ],
        ),
      ),
    );
  }
}
