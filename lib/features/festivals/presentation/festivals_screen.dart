import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/observance_classifier.dart';
import '../../../data/models/observance_model.dart';
import '../../../data/services/ad_service.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

enum _FestivalFilter {
  festivals,
  upcoming,
  vratham,
  pournami,
  amavasai,
  ekadashi,
  pradosham,
  all,
}

/// Screen 4: Festival Calendar displaying 2026 Tamil festivals & Hindu
/// observances with clear Major Festivals vs Vratham separation.
class FestivalsScreen extends ConsumerStatefulWidget {
  const FestivalsScreen({super.key});

  @override
  ConsumerState<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends ConsumerState<FestivalsScreen> {
  _FestivalFilter _filter = _FestivalFilter.festivals;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(languageProvider));
    final selectedDate = ref.watch(selectedDateProvider);
    final obsAsync = ref.watch(allObservancesProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Column(
        children: [
          const HeritageHeader(activeRoute: '/festivals'),
          Expanded(
            child: obsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (all) {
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
              _FestivalFilter.all => true,
            };
          }).toList(growable: false);

          final grouped = <String, List<ObservanceModel>>{};
          for (final item in filtered) {
            final ym = item.date.substring(0, 7);
            grouped.putIfAbsent(ym, () => []).add(item);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: strings.isTamil
                        ? 'விழா அல்லது விரதம் தேடுக...'
                        : 'Search festivals or observances...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.35),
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
              const SizedBox(height: 6),
              Expanded(
                child: grouped.isEmpty
                    ? Center(
                        child: Text(
                          strings.isTamil
                              ? 'விழாக்கள் எதுவும் இல்லை'
                              : 'No matching observances found',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: grouped.length,
                        itemBuilder: (context, idx) {
                          final ym = grouped.keys.elementAt(idx);
                          final items = grouped[ym]!;
                          final monthDate =
                              DateTimeUtils.parseIsoDate('$ym-01');
                          final monthHeader =
                              DateFormat('MMMM yyyy').format(monthDate);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 4,
                                ),
                                child: Text(
                                  monthHeader,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: cs.primary,
                                      ),
                                ),
                              ),
                              PremiumCard(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Column(
                                  children: List.generate(items.length, (i) {
                                    final obs = items[i];
                                    final badgeColor =
                                        ObservanceClassifier.colorFor(obs.name);
                                    return Column(
                                      children: [
                                        ListTile(
                                          leading: SizedBox(
                                            width: 112,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 52,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    vertical: 7,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: badgeColor.withValues(
                                                      alpha: 0.12,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    DateTimeUtils
                                                        .formatShortDate(
                                                      obs.date,
                                                    ),
                                                    textAlign:
                                                        TextAlign.center,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelMedium
                                                        ?.copyWith(
                                                          color: badgeColor,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          fontFeatures: const [
                                                            FontFeature
                                                                .tabularFigures(),
                                                          ],
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: Image.asset(
                                                    ObservanceClassifier
                                                        .assetForObservance(
                                                      obs.name,
                                                    ),
                                                    width: 46,
                                                    height: 46,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (_, _, _) =>
                                                            const SizedBox
                                                                .shrink(),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          title: Text(
                                            obs.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '${obs.tamilMonthName ?? ''} ${obs.tamilDay ?? ''} • ${obs.tithiName ?? ''} (${obs.tithiPaksha ?? ''})',
                                          ),
                                          trailing: Icon(
                                            ObservanceClassifier.iconFor(
                                              obs.name,
                                            ),
                                            size: 20,
                                            color: badgeColor,
                                          ),
                                          onTap: () => _showFestivalDetail(
                                            context,
                                            obs,
                                            strings,
                                          ),
                                        ),
                                        if (i < items.length - 1)
                                          const Divider(height: 1),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              const AdBannerSlot(placementName: 'festivals'),
            ],
          );
        },
      ),
          ),
        ],
      ),
    );
  }

  void _showFestivalDetail(
    BuildContext context,
    ObservanceModel obs,
    AppStrings strings,
  ) {
    final parsed = DateTimeUtils.parseIsoDate(obs.date);
    final accent = ObservanceClassifier.colorFor(obs.name);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  ObservanceClassifier.assetForObservance(obs.name),
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  IconBadge(
                    icon: ObservanceClassifier.iconFor(obs.name),
                    color: accent,
                    size: 44,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      obs.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                DateTimeUtils.formatDisplayDate(parsed),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              if (obs.tamilMonthName != null && obs.tamilDay != null)
                Text(
                  '${obs.tamilMonthName} ${obs.tamilDay}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (obs.tithiName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${strings.tithi}: ${obs.tithiName} (${obs.tithiPaksha ?? ''})',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    ref.read(selectedDateProvider.notifier).setDate(parsed);
                    context.go('/panchangam');
                  },
                  icon: const Icon(Icons.auto_stories_rounded),
                  label: Text(strings.viewDayPanchangam),
                ),
              ),
            ],
          ),
        );
      },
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
