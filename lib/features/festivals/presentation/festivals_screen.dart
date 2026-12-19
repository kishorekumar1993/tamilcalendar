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

enum _MainTab { all, festivals, holidays, vratham }

enum _VrathamSubFilter { all, pournami, amavasai, ekadashi, pradosham }

/// Screen 4: Redesigned Festival & Holiday Calendar with compact Search + Year
/// pill, 4-tab SegmentedButton (All / Festivals / Holidays / Vratham),
/// a featured "Next Up" highlight card, and clean month-grouped cards.
class FestivalsScreen extends ConsumerStatefulWidget {
  const FestivalsScreen({super.key});

  @override
  ConsumerState<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends ConsumerState<FestivalsScreen> {
  _MainTab _tab = _MainTab.all;
  _VrathamSubFilter _vrathamFilter = _VrathamSubFilter.all;
  int? _selectedYear;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedYear = ref.read(selectedDateProvider).year;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(languageProvider));
    final selectedDate = ref.watch(selectedDateProvider);
    final obsAsync = ref.watch(allObservancesProvider);
    final holidaysAsync = ref.watch(allHolidaysProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/festivals',
            title: strings.festivalsTitle,
            subtitle: strings.festivalsSubtitle,
            icon: Icons.temple_hindu_rounded,
          ),
          // Single compact Search + Year Dropdown Pill row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: strings.isTamil
                          ? 'விழா / விடுமுறை தேடுக...'
                          : 'Search festivals or holidays...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      filled: true,
                      fillColor:
                          cs.surfaceContainerHighest.withValues(alpha: 0.35),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                _YearDropdownPill(
                  selectedYear: _selectedYear,
                  allLabel: strings.allFestivals,
                  onChanged: (y) => setState(() => _selectedYear = y),
                ),
              ],
            ),
          ),
          // 4-way Segmented Tab
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_MainTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _MainTab.all,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(strings.allFestivals, maxLines: 1),
                    ),
                  ),
                  ButtonSegment(
                    value: _MainTab.festivals,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        strings.isTamil ? 'விழாக்கள்' : 'Festivals',
                        maxLines: 1,
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: _MainTab.holidays,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        strings.isTamil ? 'விடுமுறை' : 'Holidays',
                        maxLines: 1,
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: _MainTab.vratham,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        strings.isTamil ? 'விரதம்' : 'Vratham',
                        maxLines: 1,
                      ),
                    ),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (sel) => setState(() => _tab = sel.first),
              ),
            ),
          ),
          if (_tab == _MainTab.vratham) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _SubChip(
                    label: strings.allFestivals,
                    selected: _vrathamFilter == _VrathamSubFilter.all,
                    onTap: () =>
                        setState(() => _vrathamFilter = _VrathamSubFilter.all),
                  ),
                  _SubChip(
                    label: strings.pournami,
                    selected: _vrathamFilter == _VrathamSubFilter.pournami,
                    onTap: () => setState(
                        () => _vrathamFilter = _VrathamSubFilter.pournami),
                  ),
                  _SubChip(
                    label: strings.amavasai,
                    selected: _vrathamFilter == _VrathamSubFilter.amavasai,
                    onTap: () => setState(
                        () => _vrathamFilter = _VrathamSubFilter.amavasai),
                  ),
                  _SubChip(
                    label: strings.ekadashi,
                    selected: _vrathamFilter == _VrathamSubFilter.ekadashi,
                    onTap: () => setState(
                        () => _vrathamFilter = _VrathamSubFilter.ekadashi),
                  ),
                  _SubChip(
                    label: strings.pradosham,
                    selected: _vrathamFilter == _VrathamSubFilter.pradosham,
                    onTap: () => setState(
                        () => _vrathamFilter = _VrathamSubFilter.pradosham),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: obsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (obsList) => holidaysAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (holidays) => _buildContent(
                  context,
                  obsList,
                  holidays,
                  selectedDate,
                  strings,
                ),
              ),
            ),
          ),
          const AdBannerSlot(placementName: 'festivals'),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<ObservanceModel> obsList,
    List<HolidayModel> holidays,
    DateTime selectedDate,
    AppStrings strings,
  ) {
    final entries = <_CalendarEntry>[];
    final q = _query.toLowerCase();

    bool matchesYear(String dateIso) =>
        _selectedYear == null || dateIso.startsWith('$_selectedYear-');

    final addedObsKeys = <String>{};

    if (_tab == _MainTab.all || _tab == _MainTab.festivals) {
      for (final o in obsList) {
        if (!matchesYear(o.date)) continue;
        // 'All' shows EVERY observance (festivals + vrathams); 'Festivals' shows major festivals.
        if (_tab == _MainTab.festivals &&
            !ObservanceClassifier.isMajorFestival(o.name)) {
          continue;
        }
        if (q.isNotEmpty && !o.name.toLowerCase().contains(q)) continue;
        entries.add(_CalendarEntry.observance(o));
        addedObsKeys.add('${o.date}|${o.name.trim().toLowerCase()}');
      }
    }

    if (_tab == _MainTab.all ||
        _tab == _MainTab.festivals ||
        _tab == _MainTab.holidays) {
      final grouped =
          <String, ({HolidayModel primary, List<HolidayCategory> cats})>{};
      for (final h in holidays) {
        if (!matchesYear(h.date)) continue;
        // Filter holidays by active tab while never dropping Muslim/Christian/Jain/Hindu festivals.
        if (_tab == _MainTab.festivals &&
            h.category != HolidayCategory.religious) {
          continue;
        }
        if (_tab == _MainTab.holidays &&
            h.category == HolidayCategory.religious) {
          continue;
        }
        if (q.isNotEmpty &&
            !h.nameEn.toLowerCase().contains(q) &&
            !h.nameTa.toLowerCase().contains(q)) {
          continue;
        }
        // Skip only if the exact same Tamil name & date was already added from observances.
        final obsKey = '${h.date}|${h.nameTa.trim().toLowerCase()}';
        if (addedObsKeys.contains(obsKey)) {
          continue;
        }
        final key = '${h.date}|${h.nameEn.trim().toLowerCase()}';
        final existing = grouped[key];
        if (existing == null) {
          grouped[key] = (primary: h, cats: [h.category]);
        } else if (!existing.cats.contains(h.category)) {
          existing.cats.add(h.category);
        }
      }
      for (final g in grouped.values) {
        entries.add(_CalendarEntry.holiday(g.primary, categories: g.cats));
      }
    }

    if (_tab == _MainTab.vratham) {
      for (final o in obsList) {
        if (!matchesYear(o.date)) continue;
        if (ObservanceClassifier.isMajorFestival(o.name)) continue;
        final matchesSub = switch (_vrathamFilter) {
          _VrathamSubFilter.all => true,
          _VrathamSubFilter.pournami => o.name.contains('பௌர்ணமி'),
          _VrathamSubFilter.amavasai => o.name.contains('அமாவாசை'),
          _VrathamSubFilter.ekadashi => o.name.contains('ஏகாதசி'),
          _VrathamSubFilter.pradosham => o.name.contains('பிரதோஷம்'),
        };
        if (!matchesSub) continue;
        if (q.isNotEmpty && !o.name.toLowerCase().contains(q)) continue;
        entries.add(_CalendarEntry.observance(o));
      }
    }

    entries.sort((a, b) => a.date.compareTo(b.date));

    if (entries.isEmpty) {
      return Center(
        child: Text(
          strings.isTamil
              ? 'விழாக்கள் எதுவும் இல்லை'
              : 'No matching festivals or holidays',
        ),
      );
    }

    // Featured "Next Up" entry on or after selectedDate
    final todayIso = DateTimeUtils.toIsoDate(selectedDate);
    _CalendarEntry? nextUp;
    if (_query.isEmpty) {
      for (final e in entries) {
        if (e.date.compareTo(todayIso) >= 0) {
          nextUp = e;
          break;
        }
      }
    }

    final grouped = <String, List<_CalendarEntry>>{};
    for (final e in entries) {
      grouped.putIfAbsent(e.date.substring(0, 7), () => []).add(e);
    }

    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
      itemCount: grouped.length + (nextUp != null ? 1 : 0),
      itemBuilder: (context, idx) {
        if (nextUp != null && idx == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _NextUpHighlightCard(
              entry: nextUp,
              selectedDate: selectedDate,
              strings: strings,
              onTap: () => _openEntry(context, nextUp!, strings),
            ),
          );
        }

        final groupIdx = nextUp != null ? idx - 1 : idx;
        final ym = grouped.keys.elementAt(groupIdx);
        final items = grouped[ym]!;
        final monthDate = DateTimeUtils.parseIsoDate('$ym-01');
        final monthHeader = DateFormat('MMMM yyyy').format(monthDate);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 8),
              child: SectionTitle(
                title: monthHeader,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${items.length}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ),
            ),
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
                boxShadow: Theme.of(context).brightness == Brightness.dark
                    ? null
                    : [
                        BoxShadow(
                          color:
                              const Color(0xFF5C3D1E).withValues(alpha: 0.045),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Column(
                children: [
                  Container(
                    height: 3,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFE5B85B), Color(0xFFC88A1E)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: List.generate(items.length, (i) {
                        final entry = items[i];
                        return Column(
                          children: [
                            if (entry.observance != null)
                              _FestivalRow(
                                obs: entry.observance!,
                                onTap: () =>
                                    _openEntry(context, entry, strings),
                              )
                            else
                              _HolidayRow(
                                holiday: entry.holiday!,
                                categories: entry.holidayCategories,
                                isTamil: strings.isTamil,
                                onTap: () =>
                                    _openEntry(context, entry, strings),
                              ),
                            if (i < items.length - 1) const Divider(height: 1),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _openEntry(
    BuildContext context,
    _CalendarEntry entry,
    AppStrings strings,
  ) {
    if (entry.observance != null) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) =>
            _FestivalDetailSheet(obs: entry.observance!, strings: strings),
      );
    } else if (entry.holiday != null) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) =>
            _HolidayDetailSheet(
              holiday: entry.holiday!,
              categories: entry.holidayCategories,
              strings: strings,
            ),
      );
    }
  }
}

class _CalendarEntry {
  const _CalendarEntry._({
    this.observance,
    this.holiday,
    this.holidayCategories = const [],
  });

  factory _CalendarEntry.observance(ObservanceModel o) =>
      _CalendarEntry._(observance: o);

  factory _CalendarEntry.holiday(
    HolidayModel h, {
    List<HolidayCategory>? categories,
  }) =>
      _CalendarEntry._(
        holiday: h,
        holidayCategories: categories ?? [h.category],
      );

  final ObservanceModel? observance;
  final HolidayModel? holiday;
  final List<HolidayCategory> holidayCategories;

  String get date => observance?.date ?? holiday!.date;
}

class _YearDropdownPill extends StatelessWidget {
  const _YearDropdownPill({
    required this.selectedYear,
    required this.allLabel,
    required this.onChanged,
  });

  final int? selectedYear;
  final String allLabel;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopupMenuButton<int?>(
      tooltip: 'Filter by Year',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: onChanged,
      itemBuilder: (_) => [
        PopupMenuItem<int?>(value: null, child: Text(allLabel)),
        for (final y in const [2026, 2027, 2028])
          PopupMenuItem<int?>(value: y, child: Text('$y')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF241D1A) : const Color(0xFFFFFBF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selectedYear != null
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedYear != null ? '$selectedYear' : allLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, size: 17, color: cs.primary),
          ],
        ),
      ),
    );
  }
}

class _NextUpHighlightCard extends StatelessWidget {
  const _NextUpHighlightCard({
    required this.entry,
    required this.selectedDate,
    required this.strings,
    required this.onTap,
  });

  final _CalendarEntry entry;
  final DateTime selectedDate;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsed = DateTimeUtils.parseIsoDate(entry.date);
    final diffDays = parsed.difference(DateTimeUtils.dateOnly(selectedDate)).inDays;
    final countdown = diffDays == 0
        ? strings.today
        : (strings.isTamil ? '$diffDays நாட்களில்' : 'In $diffDays days');

    final title = entry.observance?.name ??
        (strings.isTamil ? entry.holiday!.nameTa : entry.holiday!.nameEn);
    final sub = entry.observance != null
        ? '${entry.observance!.tamilMonthName ?? ''} ${entry.observance!.tamilDay ?? ''} • ${entry.observance!.tithiName ?? ''}'
        : entry.holiday!.source;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8E1822), Color(0xFF5D0D14)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE0B152), width: 1.2),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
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
                      color: const Color(0xFFFFDE95).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFFDE95).withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '${strings.isTamil ? 'அடுத்த விசேஷம்' : 'NEXT UP'} • $countdown',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFFFE3A3),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateTimeUtils.formatDisplayDate(parsed)} • $sub',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Color(0xFFFFDE95),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubChip extends StatelessWidget {
  const _SubChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _HolidayRow extends StatelessWidget {
  const _HolidayRow({
    required this.holiday,
    required this.categories,
    required this.isTamil,
    required this.onTap,
  });

  final HolidayModel holiday;
  final List<HolidayCategory> categories;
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
            () {
              final dedicated = ObservanceClassifier.dedicatedAssetFor(
                holiday.nameEn,
              );
              if (dedicated != null) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    dedicated,
                    width: 54,
                    height: 54,
                    cacheWidth: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => PanchangamEmblem(
                      type: emblem,
                      accentColor: color,
                      size: 54,
                    ),
                  ),
                );
              }
              return SizedBox(
                width: 54,
                height: 54,
                child: Center(
                  child: Text(
                    ObservanceClassifier.emojiFor(holiday.nameEn),
                    style: const TextStyle(fontSize: 32, height: 1.0),
                  ),
                ),
              );
            }(),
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
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      for (final cat in categories)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _shortCatLabel(cat, isTamil),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9.5,
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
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

  static String _shortCatLabel(HolidayCategory cat, bool isTamil) {
    return switch (cat) {
      HolidayCategory.national => isTamil ? 'தேசிய விடுமுறை' : 'National',
      HolidayCategory.government => isTamil ? 'அரசு விடுமுறை' : 'Government',
      HolidayCategory.religious => isTamil ? 'மத விழா' : 'Religious',
    };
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
    required this.categories,
    required this.strings,
  });

  final HolidayModel holiday;
  final List<HolidayCategory> categories;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final parsed = DateTimeUtils.parseIsoDate(holiday.date);
    final (emblem, color) = _HolidayRow._emblemForHoliday(holiday);
    final locationId = ref.watch(selectedLocationIdProvider);
    final repo = ref.watch(panchangamRepositoryProvider);

    final categoryLabel = categories
        .map((c) => switch (c) {
              HolidayCategory.national => strings.nationalHolidays,
              HolidayCategory.government => strings.govtHolidays,
              HolidayCategory.religious => strings.religiousFestivals,
            })
        .join(' • ');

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
                          cacheWidth: 720,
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
                cacheWidth: 180,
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
