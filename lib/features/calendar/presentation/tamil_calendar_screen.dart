import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/observance_classifier.dart';
import '../../../data/models/daily_panchangam_model.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

/// Screen 3: Heritage Tamil Calendar with day-varying temple header,
/// maroon-gold month banner, elevated day tiles, and diya preview card.
class TamilCalendarScreen extends ConsumerWidget {
  const TamilCalendarScreen({super.key});

  static const _tamilWeekdays = ['ஞா', 'தி', 'செ', 'பு', 'வி', 'வெ', 'ச'];
  static const _englishWeekdays = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  static const _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final ym = ref.watch(calendarMonthProvider);
    final year = ym.year;
    final month = ym.month;
    final selectedDate = ref.watch(selectedDateProvider);
    final monthAsync = ref.watch(monthPanchangamProvider);
    final cs = Theme.of(context).colorScheme;
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final canPrevMonth =
        !(year == AppConstants.minSupportedYear && month == 1);
    final canNextMonth =
        !(year == AppConstants.maxSupportedYear && month == 12);

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/calendar',
            title: strings.calendarTitle,
            subtitle: strings.calendarSubtitle,
            icon: Icons.calendar_month_rounded,
          ),
          Expanded(
            child: monthAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (days) {
                if (days.isEmpty) {
                  return Center(child: Text(strings.noDataForDate));
                }

                final firstEnglishDate = DateTime(year, month, 1);
                final englishMonthTitle =
                    DateFormat('MMMM yyyy').format(firstEnglishDate);

                final tamilMonths =
                    days.map((d) => d.tamilMonthName).toSet().toList();
                final tamilYears =
                    days.map((d) => d.tamilYearName).toSet().toList();
                final tamilSubtitle =
                    '${tamilMonths.join(' – ')} • ${tamilYears.join(' / ')}';

                final leadingEmpty = firstEnglishDate.weekday % 7;
                final byDay = {
                  for (final d in days) DateTimeUtils.parseIsoDate(d.date).day: d,
                };

                final selectedInMonth =
                    selectedDate.year == year && selectedDate.month == month
                        ? byDay[selectedDate.day]
                        : days.first;

                final majorFestivalDays = days
                    .where((d) =>
                        d.observances.any(ObservanceClassifier.isMajorFestival))
                    .toList(growable: false);
                final vrathamDays = days
                    .where((d) => d.observances.any((o) =>
                        o.contains('பௌர்ணமி') ||
                        o.contains('அமாவாசை') ||
                        o.contains('ஏகாதசி') ||
                        o.contains('பிரதோஷம்') ||
                        o.contains('சதுர்த்தி') ||
                        o.contains('சஷ்டி') ||
                        o.contains('கிருத்திகை') ||
                        o.contains('திருவோணம்') ||
                        o.contains('சிவராத்திரி')))
                    .toList(growable: false);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    // Rich Illustrated Maroon-Gold Month Banner
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF8E1822),
                            Color(0xFF630D14),
                            Color(0xFF7D151D),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE0B152),
                          width: 1.3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF630D14)
                                .withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: 0.28,
                                child: Image.asset(
                                  'assets/images/header_festival_lamps.jpg',
                                  cacheWidth: 720,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      const Color(0xFF630D14)
                                          .withValues(alpha: 0.72),
                                      const Color(0xFF4B090E)
                                          .withValues(alpha: 0.8),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                        children: [
                          _BannerArrowButton(
                            icon: Icons.chevron_left_rounded,
                            onPressed: canPrevMonth
                                ? () => ref
                                    .read(calendarMonthProvider.notifier)
                                    .previousMonth()
                                : null,
                          ),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _showMonthYearPicker(
                                context,
                                ref,
                                year,
                                month,
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          englishMonthTitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.2,
                                              ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Color(0xFFFFDE95),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tamilSubtitle,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: const Color(0xFFFFDE95),
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          _BannerArrowButton(
                            icon: Icons.chevron_right_rounded,
                            onPressed: canNextMonth
                                ? () => ref
                                    .read(calendarMonthProvider.notifier)
                                    .nextMonth()
                                : null,
                          ),
                        ],
                      ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Gold-Topped Heritage Calendar Grid Card
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1E1917)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF332B27)
                              : const Color(0xFFEAE1D5).withValues(alpha: 0.85),
                          width: 0.9,
                        ),
                        boxShadow: Theme.of(context).brightness ==
                                Brightness.dark
                            ? null
                            : [
                                BoxShadow(
                                  color: const Color(0xFF5C3D1E)
                                      .withValues(alpha: 0.055),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 3.5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFE5B85B), Color(0xFFC88A1E)],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFF2A211C)
                                        : const Color(0xFFF9EFE0),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: List.generate(7, (i) {
                                      final label = strings.isTamil
                                          ? _tamilWeekdays[i]
                                          : _englishWeekdays[i];
                                      final isSun = i == 0;
                                      return Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 2),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          decoration: isSun
                                              ? BoxDecoration(
                                                  color: const Color(0xFF8B1E24)
                                                      .withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(9),
                                                )
                                              : null,
                                          alignment: Alignment.center,
                                          child: Text(
                                            label,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  color: isSun
                                                      ? const Color(0xFF8B1E24)
                                                      : cs.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: leadingEmpty + days.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 4,
                              crossAxisSpacing: 4,
                              childAspectRatio: 0.98,
                            ),
                            itemBuilder: (context, index) {
                              if (index < leadingEmpty) {
                                return const SizedBox.shrink();
                              }
                              final dayNum = index - leadingEmpty + 1;
                              final record = byDay[dayNum];
                              if (record == null) {
                                return const SizedBox.shrink();
                              }

                              final cellDate = DateTime(
                                year,
                                month,
                                dayNum,
                              );
                              final isSelected =
                                  DateTimeUtils.dateOnly(selectedDate) ==
                                      cellDate;
                              final isToday = today == cellDate;
                              final isSunday =
                                  cellDate.weekday == DateTime.sunday;

                              return _CalendarDayCell(
                                englishDay: dayNum,
                                record: record,
                                isSelected: isSelected,
                                isToday: isToday,
                                isSunday: isSunday,
                                onTap: () => ref
                                    .read(selectedDateProvider.notifier)
                                    .setDate(cellDate),
                              );
                                },
                              ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Legend Pill Strip
                    PremiumCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      borderRadius: 14,
                      child: _CalendarLegend(strings: strings),
                    ),

                    // Selected-Day Preview Card with Diya Illustration
                    if (selectedInMonth != null) ...[
                      const SizedBox(height: 12),
                      _SelectedDayHeritageCard(
                        record: selectedInMonth,
                        strings: strings,
                        onOpenFull: () => context.go('/panchangam'),
                      ),
                    ],

                    if (majorFestivalDays.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _SectionHeader(
                        title: strings.majorFestivals,
                        icon: Icons.temple_hindu_rounded,
                        color: const Color(0xFFC88A1E),
                      ),
                      const SizedBox(height: 8),
                      _MonthlyObservanceList(
                        records: majorFestivalDays,
                        onlyMajor: true,
                        onTapDate: (d) {
                          ref.read(selectedDateProvider.notifier).setDate(d);
                          context.go('/panchangam');
                        },
                      ),
                    ],

                    if (vrathamDays.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _SectionHeader(
                        title: strings.vrathamDays,
                        icon: Icons.auto_awesome_rounded,
                        color: cs.primary,
                      ),
                      const SizedBox(height: 8),
                      _MonthlyObservanceList(
                        records: vrathamDays,
                        onlyMajor: false,
                        onTapDate: (d) {
                          ref.read(selectedDateProvider.notifier).setDate(d);
                          context.go('/panchangam');
                        },
                      ),
                    ],

                    const SizedBox(height: 12),
                    const AdBannerSlot(placementName: 'calendar'),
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

class _BannerArrowButton extends StatelessWidget {
  const _BannerArrowButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: onPressed == null ? 0.06 : 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null
                ? Colors.white.withValues(alpha: 0.3)
                : const Color(0xFFFFDE95),
          ),
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.englishDay,
    required this.record,
    required this.isSelected,
    required this.isToday,
    required this.isSunday,
    required this.onTap,
  });

  final int englishDay;
  final DailyPanchangamModel record;
  final bool isSelected;
  final bool isToday;
  final bool isSunday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final obs = record.observances;

    final hasFestival = obs.any(ObservanceClassifier.isMajorFestival);
    final hasPournami = obs.any((o) => o.contains('பௌர்ணமி'));
    final hasAmavasai = obs.any((o) => o.contains('அமாவாசை'));
    final hasEkadashi = obs.any((o) => o.contains('ஏகாதசி'));
    final hasPradosham = obs.any((o) => o.contains('பிரதோஷம்'));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF981B25), Color(0xFF5D0D14)],
                )
              : null,
          color: isSelected
              ? null
              : hasFestival
                  ? const Color(0xFFC88A1E).withValues(alpha: isDark ? 0.22 : 0.14)
                  : isSunday
                      ? const Color(0xFF8B1E24)
                          .withValues(alpha: isDark ? 0.14 : 0.05)
                      : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border.all(color: const Color(0xFFE5B85B), width: 1.5)
              : isToday
                  ? Border.all(color: const Color(0xFFC88A1E), width: 1.4)
                  : null,
          boxShadow: isSelected && !isDark
              ? [
                  BoxShadow(
                    color: const Color(0xFF7B161E).withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$englishDay',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.1,
                  fontWeight:
                      isSelected || isToday ? FontWeight.w900 : FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : isSunday
                          ? const Color(0xFF9E1F28)
                          : cs.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '${record.tamilDay}',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? const Color(0xFFFFDF96)
                      : const Color(0xFFB57214),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasFestival) const _Dot(color: Color(0xFFE65100)),
                    if (hasPournami) const _Dot(color: Color(0xFFE09F1F)),
                    if (hasAmavasai) const _Dot(color: Color(0xFF283593)),
                    if (hasEkadashi) const _Dot(color: Color(0xFF137342)),
                    if (hasPradosham) const _Dot(color: Color(0xFF9E1F28)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedDayHeritageCard extends StatelessWidget {
  const _SelectedDayHeritageCard({
    required this.record,
    required this.strings,
    required this.onOpenFull,
  });

  final DailyPanchangamModel record;
  final AppStrings strings;
  final VoidCallback onOpenFull;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final parsed = DateTimeUtils.parseIsoDate(record.date);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF241C18), Color(0xFF1A1412)]
              : const [Color(0xFFFFFCF5), Color(0xFFFDF2DD)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF3D3128) : const Color(0xFFE5CFA6),
          width: 1.1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6B4C35).withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            bottom: -6,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.25 : 0.85,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/diya_lamp.jpg',
                    width: 105,
                    height: 105,
                    cacheWidth: 240,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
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
                    colors: isDark
                        ? [
                            const Color(0xFF241C18),
                            const Color(0xFF241C18).withValues(alpha: 0.9),
                            const Color(0xFF1A1412).withValues(alpha: 0.45),
                          ]
                        : [
                            const Color(0xFFFFFCF5),
                            const Color(0xFFFFFCF5).withValues(alpha: 0.92),
                            const Color(0xFFFDF2DD).withValues(alpha: 0.35),
                          ],
                    stops: const [0.0, 0.56, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 3,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE5B85B), Color(0xFFC88A1E)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        DateTimeUtils.formatDisplayDate(parsed),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _BannerActionButton(
                      label: strings.panchangamTab,
                      onTap: onOpenFull,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${record.tamilMonthName} ${record.tamilDay}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? const Color(0xFFFFE4B5)
                        : const Color(0xFF6B0F17),
                  ),
                ),
                Text(
                  record.weekdayTamil,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFFF2C15A)
                        : const Color(0xFF8B1E24),
                  ),
                ),
                const SizedBox(height: 10),
                _PreviewInfoRow(
                  icon: Icons.spa_rounded,
                  label: strings.tithi,
                  value: '${record.tithiName} (${record.tithiPaksha})',
                ),
                const SizedBox(height: 4),
                _PreviewInfoRow(
                  icon: Icons.stars_rounded,
                  label: strings.nakshatram,
                  value: record.nakshatraName,
                ),
                const SizedBox(height: 4),
                _PreviewInfoRow(
                  icon: Icons.schedule_rounded,
                  label: strings.rahuKalam,
                  value: DateTimeUtils.formatTimeRange(
                    record.rahuKalamStart,
                    record.rahuKalamEnd,
                  ),
                ),
                if (record.observances.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: record.observances.map((obs) {
                      final color = ObservanceClassifier.colorFor(obs);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          obs,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerActionButton extends StatelessWidget {
  const _BannerActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8E1822), Color(0xFF630D14)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE0B152), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFFFFDE95),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewInfoRow extends StatelessWidget {
  const _PreviewInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFFC88A1E)),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            '$label: $value',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyObservanceList extends StatelessWidget {
  const _MonthlyObservanceList({
    required this.records,
    required this.onlyMajor,
    required this.onTapDate,
  });

  final List<DailyPanchangamModel> records;
  final bool onlyMajor;
  final ValueChanged<DateTime> onTapDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: List.generate(records.length, (i) {
          final d = records[i];
          final parsed = DateTimeUtils.parseIsoDate(d.date);
          final names = onlyMajor
              ? d.observances
                  .where(ObservanceClassifier.isMajorFestival)
                  .toList()
              : d.observances
                  .where((o) => !ObservanceClassifier.isMajorFestival(o))
                  .toList();
          final displayNames = names.isEmpty ? d.observances : names;
          final badgeColor = ObservanceClassifier.colorFor(displayNames.first);

          return Column(
            children: [
              ListTile(
                leading: SizedBox(
                  width: 62,
                  height: 48,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          ObservanceClassifier.assetForObservance(
                            displayNames.first,
                          ),
                          cacheWidth: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: badgeColor.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${parsed.day}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontSize: 10,
                              height: 1.2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                title: Text(
                  displayNames.join(' • '),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${d.tamilMonthName} ${d.tamilDay} • ${d.tithiName}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => onTapDate(parsed),
              ),
              if (i < records.length - 1) const Divider(height: 1),
            ],
          );
        }),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _LegendItem(
          color: const Color(0xFFE65100),
          label: strings.majorFestivals,
        ),
        _LegendItem(color: const Color(0xFFE09F1F), label: strings.pournami),
        _LegendItem(color: const Color(0xFF283593), label: strings.amavasai),
        _LegendItem(color: const Color(0xFF137342), label: strings.ekadashi),
        _LegendItem(color: const Color(0xFF9E1F28), label: strings.pradosham),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

void _showMonthYearPicker(
  BuildContext context,
  WidgetRef ref,
  int initialYear,
  int initialMonth,
) {
  var pickedYear = initialYear;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int y = AppConstants.minSupportedYear;
                          y <= AppConstants.maxSupportedYear;
                          y++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ChoiceChip(
                            label: Text('$y'),
                            selected: y == pickedYear,
                            onSelected: (_) =>
                                setModalState(() => pickedYear = y),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.1,
                    ),
                    itemCount: 12,
                    itemBuilder: (ctx, idx) {
                      final m = idx + 1;
                      final selected =
                          pickedYear == initialYear && m == initialMonth;
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          ref
                              .read(calendarMonthProvider.notifier)
                              .setYearMonth(pickedYear, m);
                          Navigator.of(ctx).pop();
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? cs.primary
                                : cs.surfaceContainerHighest
                                    .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            TamilCalendarScreen._shortMonths[idx],
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : cs.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
