import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/observance_classifier.dart';
import '../../../data/models/daily_panchangam_model.dart';
import '../../../data/models/holiday_model.dart';
import '../../../data/models/observance_model.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/panchangam_emblems.dart';
import '../../../shared/widgets/premium_card.dart';

enum _FestivalFilter {
  festivals,
  national,
  government,
  religious,
  upcoming,
  vratham,
  pournami,
  amavasai,
  ekadashi,
  pradosham,
  all,
}

/// Screen 4: Festival & Holiday Calendar displaying 2026-2029 Tamil festivals,
/// National holidays, TN Govt Gazette holidays, and Religious observances.
class FestivalsScreen extends ConsumerStatefulWidget {
  const FestivalsScreen({super.key});

  @override
  ConsumerState<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends ConsumerState<FestivalsScreen> {
  _FestivalFilter _filter = _FestivalFilter.festivals;
  String _query = '';

  bool get _isHolidayMode =>
      _filter == _FestivalFilter.national ||
      _filter == _FestivalFilter.government ||
      _filter == _FestivalFilter.religious;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(languageProvider));
    final selectedDate = ref.watch(selectedDateProvider);
    final obsAsync = ref.watch(allObservancesProvider);
    final holidaysAsync = ref.watch(allHolidaysProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/festivals',
            title: strings.festivalsTitle,
            subtitle: strings.festivalsSubtitle,
            icon: Icons.temple_hindu_rounded,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              decoration: InputDecoration(
                hintText: strings.isTamil
                    ? 'விழா அல்லது விடுமுறை தேடுக...'
                    : 'Search festivals or holidays...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChipItem(
                  label: strings.majorFestivals,
                  selected: _filter == _FestivalFilter.festivals,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.festivals),
                ),
                _FilterChipItem(
                  label: strings.nationalHolidays,
                  selected: _filter == _FestivalFilter.national,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.national),
                ),
                _FilterChipItem(
                  label: strings.govtHolidays,
                  selected: _filter == _FestivalFilter.government,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.government),
                ),
                _FilterChipItem(
                  label: strings.religiousFestivals,
                  selected: _filter == _FestivalFilter.religious,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.religious),
                ),
                _FilterChipItem(
                  label: strings.upcomingOnly,
                  selected: _filter == _FestivalFilter.upcoming,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.upcoming),
                ),
                _FilterChipItem(
                  label: strings.vrathamDays,
                  selected: _filter == _FestivalFilter.vratham,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.vratham),
                ),
                _FilterChipItem(
                  label: strings.pournami,
                  selected: _filter == _FestivalFilter.pournami,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.pournami),
                ),
                _FilterChipItem(
                  label: strings.amavasai,
                  selected: _filter == _FestivalFilter.amavasai,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.amavasai),
                ),
                _FilterChipItem(
                  label: strings.ekadashi,
                  selected: _filter == _FestivalFilter.ekadashi,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.ekadashi),
                ),
                _FilterChipItem(
                  label: strings.pradosham,
                  selected: _filter == _FestivalFilter.pradosham,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.pradosham),
                ),
                _FilterChipItem(
                  label: strings.allFestivals,
                  selected: _filter == _FestivalFilter.all,
                  onSelected: () =>
                      setState(() => _filter = _FestivalFilter.all),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _isHolidayMode
                ? holidaysAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                    data: (holidays) =>
                        _buildHolidayList(context, holidays, strings),
                  )
                : obsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                    data: (all) => _buildObservanceList(
                      context,
                      all,
                      selectedDate,
                      strings,
                    ),
                  ),
          ),
          const AdBannerSlot(placementName: 'festivals'),
        ],
      ),
    );
  }

  Widget _buildHolidayList(
    BuildContext context,
    List<HolidayModel> all,
    AppStrings strings,
  ) {
    final targetCat = switch (_filter) {
      _FestivalFilter.national => HolidayCategory.national,
      _FestivalFilter.government => HolidayCategory.government,
      _ => HolidayCategory.religious,
    };

    final filtered = all.where((h) {
      if (h.category != targetCat) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return h.nameEn.toLowerCase().contains(q) ||
          h.nameTa.toLowerCase().contains(q);
    }).toList(growable: false);

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          strings.isTamil
              ? 'விடுமுறைகள் எதுவும் இல்லை'
              : 'No matching holidays found',
        ),
      );
    }

    final grouped = <String, List<HolidayModel>>{};
    for (final h in filtered) {
      final ym = h.date.substring(0, 7);
      grouped.putIfAbsent(ym, () => []).add(h);
    }

    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: grouped.length,
      itemBuilder: (context, idx) {
        final ym = grouped.keys.elementAt(idx);
        final items = grouped[ym]!;
        final monthDate = DateTimeUtils.parseIsoDate('$ym-01');
        final monthHeader = DateFormat('MMMM yyyy').format(monthDate);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Text(
                monthHeader,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
              ),
            ),
            PremiumCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: List.generate(items.length, (i) {
                  final h = items[i];
                  return Column(
                    children: [
                      _HolidayRow(
                        holiday: h,
                        isTamil: strings.isTamil,
                        onTap: () => _showHolidayDetail(context, h, strings),
                      ),
                      if (i < items.length - 1) const Divider(height: 1),
                    ],
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildObservanceList(
    BuildContext context,
    List<ObservanceModel> all,
    DateTime selectedDate,
    AppStrings strings,
  ) {
    final todayIso = DateTimeUtils.toIsoDate(selectedDate);
    final filtered = all.where((o) {
      if (_query.isNotEmpty &&
          !o.name.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return switch (_filter) {
        _FestivalFilter.festivals =>
          ObservanceClassifier.isMajorFestival(o.name),
        _FestivalFilter.upcoming => o.date.compareTo(todayIso) >= 0,
        _FestivalFilter.vratham =>
          !ObservanceClassifier.isMajorFestival(o.name),
        _FestivalFilter.pournami => o.name.contains('பௌர்ணமி'),
        _FestivalFilter.amavasai => o.name.contains('அமாவாசை'),
        _FestivalFilter.ekadashi => o.name.contains('ஏகாதசி'),
        _FestivalFilter.pradosham => o.name.contains('பிரதோஷம்'),
        _ => true,
      };
    }).toList(growable: false);

    final grouped = <String, List<ObservanceModel>>{};
    for (final item in filtered) {
      final ym = item.date.substring(0, 7);
      grouped.putIfAbsent(ym, () => []).add(item);
    }

    if (grouped.isEmpty) {
      return Center(
        child: Text(
          strings.isTamil
              ? 'விழாக்கள் எதுவும் இல்லை'
              : 'No matching observances found',
        ),
      );
    }

    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: grouped.length,
      itemBuilder: (context, idx) {
        final ym = grouped.keys.elementAt(idx);
        final items = grouped[ym]!;
        final monthDate = DateTimeUtils.parseIsoDate('$ym-01');
        final monthHeader = DateFormat('MMMM yyyy').format(monthDate);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Text(
                monthHeader,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
              ),
            ),
            PremiumCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: List.generate(items.length, (i) {
                  final obs = items[i];
                  return Column(
                    children: [
                      _FestivalRow(
                        obs: obs,
                        onTap: () => _showFestivalDetail(context, obs, strings),
                      ),
                      if (i < items.length - 1) const Divider(height: 1),
                    ],
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showFestivalDetail(
    BuildContext context,
    ObservanceModel obs,
    AppStrings strings,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FestivalDetailSheet(obs: obs, strings: strings),
    );
  }

  void _showHolidayDetail(
    BuildContext context,
    HolidayModel holiday,
    AppStrings strings,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HolidayDetailSheet(holiday: holiday, strings: strings),
    );
  }
}

class _HolidayRow extends StatelessWidget {
  const _HolidayRow({
    required this.holiday,
    required this.isTamil,
    required this.onTap,
  });

  final HolidayModel holiday;
  final bool isTamil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final parsed = DateTimeUtils.parseIsoDate(holiday.date);
    final dayNum = parsed.day.toString().padLeft(2, '0');
    final monthShort = DateFormat('MMM').format(parsed).toUpperCase();
    final (emblem, color) = _emblemForHoliday(holiday);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            PanchangamEmblem(type: emblem, accentColor: color, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTamil ? holiday.nameTa : holiday.nameEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isTamil ? holiday.nameEn : holiday.nameTa,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (holiday.notes != null && holiday.notes!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      holiday.notes!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dayNum,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    monthShort,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static (PanchangamEmblemType, Color) _emblemForHoliday(HolidayModel h) {
    if (h.category == HolidayCategory.national) {
      return (PanchangamEmblemType.nationalHoliday, const Color(0xFF1A4B8C));
    }
    return switch (h.religion) {
      'Christian' => (
          PanchangamEmblemType.christianFestival,
          const Color(0xFF5E35B1),
        ),
      'Muslim' => (
          PanchangamEmblemType.muslimFestival,
          const Color(0xFF137342),
        ),
      'Jain' => (
          PanchangamEmblemType.jainFestival,
          const Color(0xFFD98218),
        ),
      'Hindu' => (
          PanchangamEmblemType.templeFestivals,
          const Color(0xFF8B1E24),
        ),
      _ => (
          PanchangamEmblemType.governmentHoliday,
          const Color(0xFF8B1E24),
        ),
    };
  }
}

class _HolidayDetailSheet extends ConsumerWidget {
  const _HolidayDetailSheet({
    required this.holiday,
    required this.strings,
  });

  final HolidayModel holiday;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final parsed = DateTimeUtils.parseIsoDate(holiday.date);
    final (emblem, color) = _HolidayRow._emblemForHoliday(holiday);
    final locationId = ref.watch(selectedLocationIdProvider);
    final repo = ref.watch(panchangamRepositoryProvider);

    final categoryLabel = switch (holiday.category) {
      HolidayCategory.national => strings.nationalHolidays,
      HolidayCategory.government => strings.govtHolidays,
      HolidayCategory.religious => strings.religiousFestivals,
    };

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: FutureBuilder<DailyPanchangamModel?>(
          future: repo.getDailyPanchangam(locationId: locationId, date: parsed),
          builder: (context, snapshot) {
            final day = snapshot.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PanchangamEmblem(
                      type: emblem,
                      accentColor: color,
                      size: 54,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              categoryLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            strings.isTamil ? holiday.nameTa : holiday.nameEn,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            strings.isTamil ? holiday.nameEn : holiday.nameTa,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                PremiumCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _DetailInfoRow(
                        icon: Icons.calendar_today_rounded,
                        color: cs.primary,
                        label: strings.isTamil ? 'தேதி' : 'Date',
                        value:
                            '${DateTimeUtils.formatDisplayDate(parsed)}${day != null ? ' • ${day.weekdayTamil}' : ''}',
                      ),
                      if (day != null) ...[
                        const Divider(height: 16),
                        _DetailInfoRow(
                          icon: Icons.brightness_3_rounded,
                          color: cs.secondary,
                          label: strings.isTamil ? 'தமிழ் தேதி' : 'Tamil Date',
                          value:
                              '${day.tamilMonthName} ${day.tamilDay} • ${day.tithiName}',
                        ),
                      ],
                      const Divider(height: 16),
                      _DetailInfoRow(
                        icon: Icons.verified_rounded,
                        color: const Color(0xFF137342),
                        label: strings.isTamil ? 'ஆதாரம்' : 'Official Source',
                        value: holiday.source,
                      ),
                      if (holiday.notes != null &&
                          holiday.notes!.isNotEmpty) ...[
                        const Divider(height: 16),
                        _DetailInfoRow(
                          icon: Icons.info_outline_rounded,
                          color: color,
                          label: strings.isTamil ? 'குறிப்பு' : 'Details',
                          value: holiday.notes!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(calendarMonthProvider.notifier)
                              .setYearMonth(parsed.year, parsed.month);
                          ref
                              .read(selectedDateProvider.notifier)
                              .setDate(parsed);
                          context.go('/calendar');
                        },
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: Text(strings.calendarTab),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(selectedDateProvider.notifier)
                              .setDate(parsed);
                          context.go('/panchangam');
                        },
                        icon: const Icon(Icons.auto_stories_rounded),
                        label: Text(strings.panchangamTab),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FestivalDetailSheet extends ConsumerWidget {
  const _FestivalDetailSheet({
    required this.obs,
    required this.strings,
  });

  final ObservanceModel obs;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final parsed = DateTimeUtils.parseIsoDate(obs.date);
    final accent = ObservanceClassifier.colorFor(obs.name);
    final isMajor = ObservanceClassifier.isMajorFestival(obs.name);
    final locationId = ref.watch(selectedLocationIdProvider);
    final repo = ref.watch(panchangamRepositoryProvider);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: FutureBuilder<DailyPanchangamModel?>(
          future: repo.getDailyPanchangam(locationId: locationId, date: parsed),
          builder: (context, snapshot) {
            final day = snapshot.data;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          ObservanceClassifier.assetForObservance(obs.name),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: accent.withValues(alpha: 0.15),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x22000000),
                                Color(0xCC000000),
                              ],
                              stops: [0.3, 1.0],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isMajor
                                      ? strings.majorFestivals
                                      : strings.vrathamDays,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                obs.name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${DateTimeUtils.formatDisplayDate(parsed)}'
                                '${day != null ? ' • ${day.weekdayTamil}' : ''}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFFFFE3A3),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                PremiumCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _DetailInfoRow(
                        icon: Icons.calendar_month_rounded,
                        color: cs.primary,
                        label: strings.isTamil ? 'தமிழ் தேதி' : 'Tamil Date',
                        value: day != null
                            ? '${day.tamilMonthName} ${day.tamilDay}, ${day.tamilYearName}'
                            : '${obs.tamilMonthName ?? ''} ${obs.tamilDay ?? ''}',
                      ),
                      const Divider(height: 16),
                      _DetailInfoRow(
                        icon: Icons.brightness_3_rounded,
                        color: cs.secondary,
                        label: strings.tithi,
                        value: day != null
                            ? '${day.tithiName} (${day.tithiPaksha})'
                            : '${obs.tithiName ?? ''} (${obs.tithiPaksha ?? ''})',
                      ),
                      if (day != null) ...[
                        const Divider(height: 16),
                        _DetailInfoRow(
                          icon: Icons.stars_rounded,
                          color: const Color(0xFF137342),
                          label: strings.nakshatram,
                          value:
                              '${day.nakshatraName} (${strings.pada} ${day.nakshatraPada})',
                        ),
                        const Divider(height: 16),
                        _DetailInfoRow(
                          icon: Icons.wb_sunny_rounded,
                          color: const Color(0xFFD98218),
                          label: '${strings.sunrise} / ${strings.sunset}',
                          value:
                              '${DateTimeUtils.formatTime(day.sunrise)} • ${DateTimeUtils.formatTime(day.sunset)}',
                        ),
                        const Divider(height: 16),
                        _DetailInfoRow(
                          icon: Icons.schedule_rounded,
                          color: cs.error,
                          label: strings.rahuKalam,
                          value: DateTimeUtils.formatTimeRange(
                            day.rahuKalamStart,
                            day.rahuKalamEnd,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (day != null && day.observances.length > 1) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: day.observances.map((name) {
                      final chipColor = ObservanceClassifier.colorFor(name);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: chipColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          name,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: chipColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(calendarMonthProvider.notifier)
                              .setYearMonth(parsed.year, parsed.month);
                          ref
                              .read(selectedDateProvider.notifier)
                              .setDate(parsed);
                          context.go('/calendar');
                        },
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: Text(strings.calendarTab),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          ref
                              .read(selectedDateProvider.notifier)
                              .setDate(parsed);
                          context.go('/panchangam');
                        },
                        icon: const Icon(Icons.auto_stories_rounded),
                        label: Text(strings.panchangamTab),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconBadge(icon: icon, color: color, size: 32, iconSize: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FestivalRow extends StatelessWidget {
  const _FestivalRow({
    required this.obs,
    required this.onTap,
  });

  final ObservanceModel obs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final badgeColor = ObservanceClassifier.colorFor(obs.name);
    final parsed = DateTimeUtils.parseIsoDate(obs.date);
    final dayNum = parsed.day.toString().padLeft(2, '0');
    final monthShort = DateFormat('MMM').format(parsed).toUpperCase();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                ObservanceClassifier.assetForObservance(obs.name),
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 58,
                  height: 58,
                  color: badgeColor.withValues(alpha: 0.14),
                  child: Icon(
                    ObservanceClassifier.iconFor(obs.name),
                    color: badgeColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    obs.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${obs.tamilMonthName ?? ''} ${obs.tamilDay ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (obs.tithiName != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${obs.tithiName} • ${obs.tithiPaksha ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dayNum,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    monthShort,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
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

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
