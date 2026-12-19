import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/panchangam_emblems.dart';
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
              error: (err, _) => AsyncErrorView(
                message: strings.isTamil
                    ? 'பஞ்சாங்கம் தரவை ஏற்ற முடியவில்லை.'
                    : 'Could not load daily Panchangam.',
                onRetry: () => ref.invalidate(dailyPanchangamProvider),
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
                    const SizedBox(height: 14),
                    _QuickAccessRow(strings: strings),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 6),
                    const _TempleSilhouetteFooter(),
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

class _QuickAccessRow extends StatelessWidget {
  const _QuickAccessRow({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      (
        strings.isTamil ? 'நாள்காட்டி' : 'Calendar',
        Icons.calendar_month_rounded,
        const Color(0xFF8B1E24),
        () => context.go('/calendar'),
      ),
      (
        strings.isTamil ? 'பஞ்சாங்கம்' : 'Panchangam',
        Icons.auto_stories_rounded,
        const Color(0xFFC88A1E),
        () => context.go('/panchangam'),
      ),
      (
        strings.isTamil ? 'முகூர்த்தம்' : 'Muhurtham',
        Icons.schedule_rounded,
        const Color(0xFF137342),
        () => context.push('/muhurtham'),
      ),
      (
        strings.isTamil ? 'சிந்தனை' : 'Spiritual',
        Icons.menu_book_rounded,
        const Color(0xFF4A55A2),
        () => context.push('/spiritual'),
      ),
    ];

    return Row(
      children: List.generate(items.length, (i) {
        final item = items[i];
        return Expanded(
          child: InkWell(
            onTap: item.$4,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          item.$3,
                          Color.lerp(item.$3, Colors.black, 0.25)!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFFE5B85B).withValues(alpha: 0.7),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: item.$3.withValues(alpha: 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(item.$2, color: Colors.white, size: 22),
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.$1,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SubhaMuhurthamBanner extends StatelessWidget {
  const _SubhaMuhurthamBanner({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => context.push('/subha-muhurtham'),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF5A141A), Color(0xFF2D0A0D)]
                : const [Color(0xFF7D151E), Color(0xFF520B11)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE0B152),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF540B11)
                  .withValues(alpha: isDark ? 0.35 : 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.26,
                  child: Image.asset(
                    'assets/images/header_festival_lamps.jpg',
                    cacheWidth: 720,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFF520B11).withValues(alpha: 0.88),
                        const Color(0xFF7D151E).withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE0B152).withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE0B152).withValues(alpha: 0.55),
                ),
              ),
              child: const Center(
                child: PanchangamEmblem(
                  type: PanchangamEmblemType.templeFestivals,
                  accentColor: Color(0xFFFFDE95),
                  size: 32,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          strings.isTamil
                              ? 'சுபமுகூர்த்தம் 2027'
                              : 'Subha Muhurtham 2027',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0B152).withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          strings.isTamil ? 'சுப நாட்கள்' : 'Auspicious',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFFFE4B5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    strings.isTamil
                        ? 'திருமணம் • கிரகப்பிரவேசம் • சுப காரியங்கள்'
                        : 'Marriage • Housewarming • Auspicious Ceremonies',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFFFDE95).withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFFFDE95),
            ),
          ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TempleSilhouetteFooter extends StatelessWidget {
  const _TempleSilhouetteFooter();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isDark
        ? const Color(0xFFE0B152).withValues(alpha: 0.14)
        : const Color(0xFF8B6A3E).withValues(alpha: 0.16);

    return SizedBox(
      height: 36,
      width: double.infinity,
      child: CustomPaint(painter: _TempleSilhouettePainter(color: tint)),
    );
  }
}

class _TempleSilhouettePainter extends CustomPainter {
  const _TempleSilhouettePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cx = size.width / 2;
    final h = size.height;

    // Subtle horizontal base
    canvas.drawRect(Rect.fromLTWH(0, h - 2, size.width, 2), paint);

    // Central stepped gopuram silhouette
    final gopuram = Path()
      ..moveTo(cx - 26, h)
      ..lineTo(cx - 22, h - 8)
      ..lineTo(cx - 17, h - 8)
      ..lineTo(cx - 15, h - 16)
      ..lineTo(cx - 10, h - 16)
      ..lineTo(cx - 8, h - 24)
      ..lineTo(cx - 3, h - 24)
      ..lineTo(cx, h - 32)
      ..lineTo(cx + 3, h - 24)
      ..lineTo(cx + 8, h - 24)
      ..lineTo(cx + 10, h - 16)
      ..lineTo(cx + 15, h - 16)
      ..lineTo(cx + 17, h - 8)
      ..lineTo(cx + 22, h - 8)
      ..lineTo(cx + 26, h)
      ..close();
    canvas.drawPath(gopuram, paint);

    // Flanking side mandapam shrines
    for (final offset in [-76.0, 76.0]) {
      final sx = cx + offset;
      final shrine = Path()
        ..moveTo(sx - 14, h)
        ..lineTo(sx - 11, h - 7)
        ..lineTo(sx - 6, h - 7)
        ..lineTo(sx - 4, h - 15)
        ..lineTo(sx, h - 20)
        ..lineTo(sx + 4, h - 15)
        ..lineTo(sx + 6, h - 7)
        ..lineTo(sx + 11, h - 7)
        ..lineTo(sx + 14, h)
        ..close();
      canvas.drawPath(shrine, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TempleSilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}
