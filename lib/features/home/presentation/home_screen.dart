import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/panchangam_emblems.dart';
import '../../../shared/widgets/premium_card.dart';
import 'widgets/celestial_timings_card.dart';
import 'widgets/daily_timings_card.dart';
import 'widgets/panchangam_elements_grid.dart';
import 'widgets/panchangam_hero_card.dart';
import 'widgets/upcoming_festivals_card.dart';

/// Screen 1: Flagship Home Dashboard with heritage header, Hero Card,
/// horizontal Panchangam cards, quick-access tiles, and timing pills.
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
                    const SizedBox(height: 12),
                    PanchangamElementsGrid(
                      panchangam: panchangam,
                      strings: strings,
                    ),
                    const SizedBox(height: 12),
                    _QuickActionsRow(strings: strings),
                    const SizedBox(height: 12),
                    _RahuYamaHighlightRow(
                      rahuRange: DateTimeUtils.formatTimeRange(
                        panchangam.rahuKalamStart,
                        panchangam.rahuKalamEnd,
                      ),
                      yamaRange: DateTimeUtils.formatTimeRange(
                        panchangam.yamagandamStart,
                        panchangam.yamagandamEnd,
                      ),
                      strings: strings,
                    ),
                    const SizedBox(height: 12),
                    CelestialTimingsCard(
                      panchangam: panchangam,
                      strings: strings,
                    ),
                    const SizedBox(height: 12),
                    DailyTimingsCard(
                      panchangam: panchangam,
                      strings: strings,
                    ),
                    const SizedBox(height: 12),
                    upcomingAsync.whenOrNull(
                          data: (observances) => UpcomingFestivalsCard(
                            observances: observances,
                            strings: strings,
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

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        strings.calendarTab,
        PanchangamEmblemType.calendar,
        const Color(0xFF8B1E24),
        () => context.go('/calendar'),
      ),
      (
        strings.panchangamTab,
        PanchangamEmblemType.panchangamBook,
        const Color(0xFFD98218),
        () => context.go('/panchangam'),
      ),
      (
        strings.muhurthamTab,
        PanchangamEmblemType.muhurthamLamp,
        const Color(0xFF00796B),
        () => context.push('/muhurtham'),
      ),
      (
        strings.festivalsTab,
        PanchangamEmblemType.templeFestivals,
        const Color(0xFFC88A1E),
        () => context.go('/festivals'),
      ),
    ];

    return Row(
      children: List.generate(actions.length, (i) {
        final item = actions[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < actions.length - 1 ? 8 : 0),
            child: InkWell(
              onTap: item.$4,
              borderRadius: BorderRadius.circular(16),
              child: PremiumCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                borderRadius: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PanchangamEmblem(
                      type: item.$2,
                      accentColor: item.$3,
                      size: 42,
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.$1,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _RahuYamaHighlightRow extends StatelessWidget {
  const _RahuYamaHighlightRow({
    required this.rahuRange,
    required this.yamaRange,
    required this.strings,
  });

  final String rahuRange;
  final String yamaRange;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9E1F28), Color(0xFF6B0F17)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.rahuKalam,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFFFFDE95),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rahuRange,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2D1B1C)
                  : const Color(0xFFFDE8E6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFB3261E).withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.yamagandam,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? const Color(0xFFF28B82)
                        : const Color(0xFF8B1E24),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    yamaRange,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF5D0D14),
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
    );
  }
}
