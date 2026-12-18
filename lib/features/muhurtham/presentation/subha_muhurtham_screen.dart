import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/subha_muhurtham_model.dart';
import '../../../shared/widgets/premium_card.dart';

/// Dedicated Subha Muhurtham 2027 screen with featured 2027 schedules
/// (Marriage - Vakya, Housewarming - Drik), 9 ceremony guidance cards,
/// month filter chips, and a flattened lazy-loaded date list.
class SubhaMuhurthamScreen extends ConsumerStatefulWidget {
  const SubhaMuhurthamScreen({super.key, this.initialSlug});

  final String? initialSlug;

  @override
  ConsumerState<SubhaMuhurthamScreen> createState() =>
      _SubhaMuhurthamScreenState();
}

class _SubhaMuhurthamScreenState extends ConsumerState<SubhaMuhurthamScreen> {
  String? _selectedSlug;
  String? _selectedMonth; // 'YYYY-MM' or null for All

  @override
  void initState() {
    super.initState();
    _selectedSlug = widget.initialSlug;
  }

  void _selectOccasion(String slug) {
    setState(() {
      _selectedSlug = slug;
      _selectedMonth = null;
    });
  }

  void _clearOccasion() {
    setState(() {
      _selectedSlug = null;
      _selectedMonth = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(languageProvider));
    final catsAsync = ref.watch(muhurthamCategoriesProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final activeCategory = catsAsync.whenOrNull(
      data: (cats) {
        if (_selectedSlug == null) return null;
        for (final c in cats) {
          if (c.slug == _selectedSlug) return c;
        }
        return null;
      },
    );

    final canPopToList =
        activeCategory != null && widget.initialSlug == null;

    return PopScope(
      canPop: !canPopToList,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && canPopToList) {
          _clearOccasion();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (canPopToList) {
                _clearOccasion();
              } else {
                context.pop();
              }
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activeCategory != null
                    ? (strings.isTamil
                        ? activeCategory.nameTa
                        : activeCategory.nameEn)
                    : (strings.isTamil
                        ? 'சுபமுகூர்த்தம் 2027'
                        : 'Subha Muhurtham 2027'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: isDark
                      ? const Color(0xFFFFE4B5)
                      : const Color(0xFF6B0F17),
                ),
              ),
              Text(
                activeCategory != null
                    ? activeCategory.tradition
                    : (strings.isTamil
                        ? 'சுப காரியங்கள் & முகூர்த்த நாட்கள்'
                        : 'Auspicious Dates & Ceremonies'),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        body: catsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Error: $err', textAlign: TextAlign.center),
            ),
          ),
          data: (categories) {
            if (activeCategory != null) {
              return _OccasionDatesView(
                category: activeCategory,
                strings: strings,
                selectedMonth: _selectedMonth,
                onSelectMonth: (ym) => setState(() => _selectedMonth = ym),
              );
            }

            final datedSlugs = {'marriage', 'housewarming'};
            final featured = categories
                .where((c) => datedSlugs.contains(c.slug))
                .toList(growable: false);
            final guidance = categories
                .where((c) => !datedSlugs.contains(c.slug))
                .toList(growable: false);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                PremiumCard(
                  accentBorderColor:
                      const Color(0xFFC88A1E).withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: Icons.info_outline_rounded,
                        color: Color(0xFFC88A1E),
                        size: 34,
                        iconSize: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.isTamil
                              ? 'வாக்கிய மற்றும் திருக்கணித முறைகளில் நாட்கள் மாறுபடலாம். இவை பொது வழிகாட்டல் நாட்கள் மட்டுமே.'
                              : 'Vakya and Drik traditions differ in dates. Reference dates only, not personalized advice.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionTitle(
                  title: strings.isTamil
                      ? '2027 முகூர்த்த நாட்கள்'
                      : '2027 Muhurtham Schedules',
                ),
                const SizedBox(height: 10),
                for (final cat in featured) ...[
                  _FeaturedScheduleCard(
                    category: cat,
                    isTamil: strings.isTamil,
                    dateCountLabel: cat.slug == 'marriage'
                        ? (strings.isTamil ? '70 நாட்கள்' : '70 Dates')
                        : (strings.isTamil ? '12 நாட்கள்' : '12 Dates'),
                    onTap: () => _selectOccasion(cat.slug),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                SectionTitle(
                  title: strings.isTamil
                      ? 'மற்ற சுப காரிய வழிகாட்டி'
                      : 'Other Auspicious Ceremonies',
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < guidance.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _CategoryTile(
                          category: guidance[i],
                          isTamil: strings.isTamil,
                          onTap: () => _selectOccasion(guidance[i].slug),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: i + 1 < guidance.length
                            ? _CategoryTile(
                                category: guidance[i + 1],
                                isTamil: strings.isTamil,
                                onTap: () =>
                                    _selectOccasion(guidance[i + 1].slug),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  if (i + 2 < guidance.length) const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FeaturedScheduleCard extends StatelessWidget {
  const _FeaturedScheduleCard({
    required this.category,
    required this.isTamil,
    required this.dateCountLabel,
    required this.onTap,
  });

  final MuhurthamCategoryModel category;
  final bool isTamil;
  final String dateCountLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (icon, color) = _metaForSlug(category.slug);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: PremiumCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        accentBorderColor: color.withValues(alpha: 0.25),
        child: Row(
          children: [
            IconBadge(icon: icon, color: color, size: 44, iconSize: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTamil ? category.nameTa : category.nameEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${isTamil ? category.nameEn : category.nameTa} • ${category.tradition}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                dateCountLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.isTamil,
    required this.onTap,
  });

  final MuhurthamCategoryModel category;
  final bool isTamil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (icon, color) = _metaForSlug(category.slug);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: PremiumCard(
        padding: const EdgeInsets.all(13),
        borderRadius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(icon: icon, color: color, size: 36, iconSize: 18),
                const Spacer(),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isTamil ? category.nameTa : category.nameEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isTamil ? category.nameEn : category.nameTa,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccasionDatesView extends ConsumerWidget {
  const _OccasionDatesView({
    required this.category,
    required this.strings,
    required this.selectedMonth,
    required this.onSelectMonth,
  });

  final MuhurthamCategoryModel category;
  final AppStrings strings;
  final String? selectedMonth;
  final ValueChanged<String?> onSelectMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datesAsync = ref.watch(muhurthamDatesProvider(category.slug));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (icon, color) = _metaForSlug(category.slug);

    return datesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Error: $err', textAlign: TextAlign.center),
        ),
      ),
      data: (dates) {
        if (dates.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PremiumCard(
                accentBorderColor: color.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconBadge(icon: icon, color: color, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.isTamil
                                    ? category.nameTa
                                    : category.nameEn,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                category.tradition,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.isTamil
                          ? category.descriptionTa
                          : category.descriptionEn,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.isTamil
                          ? 'குறிப்பு: சுப காரியங்களுக்கு இன்றைய நல்ல நேரம், நட்சத்திரம் மற்றும் திதி விவரங்களைப் பார்த்து தேதியைத் தேர்வு செய்யலாம்.'
                          : 'Tip: Check today’s Nalla Neram, Nakshatra, and Tithi on the Muhurtham screen to pick an auspicious window.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => context.push('/muhurtham'),
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(
                          strings.isTamil
                              ? 'இன்றைய நல்ல நேரம் காண்க'
                              : "Check Today's Nalla Neram",
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final months = <String>[];
        for (final d in dates) {
          final ym = d.date.substring(0, 7);
          if (months.isEmpty || months.last != ym) {
            months.add(ym);
          }
        }

        final filtered = selectedMonth == null
            ? dates
            : dates
                .where((d) => d.date.startsWith(selectedMonth!))
                .toList(growable: false);

        // Flatten headers and items for fast, lazy ListView.builder rendering.
        final rows = <Object>[];
        String? currentYm;
        for (final item in filtered) {
          final ym = item.date.substring(0, 7);
          if (ym != currentYm) {
            currentYm = ym;
            rows.add(ym);
          }
          rows.add(item);
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: PremiumCard(
                accentBorderColor: color.withValues(alpha: 0.3),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    IconBadge(icon: icon, color: color, size: 36, iconSize: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${category.tradition} • ${filtered.length} ${strings.isTamil ? 'நாட்கள்' : 'Dates'}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.isTamil
                                ? category.descriptionTa
                                : category.descriptionEn,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(strings.isTamil ? 'அனைத்தும்' : 'All'),
                      selected: selectedMonth == null,
                      onSelected: (_) => onSelectMonth(null),
                    ),
                  ),
                  for (final ym in months)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(
                          DateFormat('MMM')
                              .format(DateTimeUtils.parseIsoDate('$ym-01')),
                        ),
                        selected: selectedMonth == ym,
                        onSelected: (_) => onSelectMonth(ym),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                itemCount: rows.length,
                itemBuilder: (context, idx) {
                  final entry = rows[idx];
                  if (entry is String) {
                    final header = DateFormat('MMMM yyyy')
                        .format(DateTimeUtils.parseIsoDate('$entry-01'));
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
                      child: Text(
                        header,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    );
                  }

                  final item = entry as MuhurthamDateModel;
                  final parsed = DateTimeUtils.parseIsoDate(item.date);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        ref
                            .read(selectedDateProvider.notifier)
                            .setDate(parsed);
                        context.go('/panchangam');
                      },
                      child: PremiumCard(
                        padding: const EdgeInsets.all(13),
                        borderRadius: 18,
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    parsed.day.toString().padLeft(2, '0'),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: color,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    DateFormat('MMM')
                                        .format(parsed)
                                        .toUpperCase(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9.5,
                                      color: color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${DateFormat('EEE, d MMM').format(parsed)}'
                                    '${item.weekdayTamil != null ? ' • ${item.weekdayTamil}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (item.tamilMonthName != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.tamilMonthName} ${item.tamilDay ?? ''} • ${item.nakshatraName ?? ''} • ${item.tithiName ?? ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: cs.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                  if (item.rahuKalamStart != null &&
                                      item.abhijitStart != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      '${strings.abhijitMuhurtham}: ${DateTimeUtils.formatTimeRange(item.abhijitStart, item.abhijitEnd)} • ${strings.rahuKalam}: ${DateTimeUtils.formatTimeRange(item.rahuKalamStart, item.rahuKalamEnd)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

(IconData, Color) _metaForSlug(String slug) {
  return switch (slug) {
    'marriage' => (Icons.favorite_rounded, const Color(0xFF8B1E24)),
    'housewarming' => (Icons.home_rounded, const Color(0xFF137342)),
    'engagement' => (Icons.ring_volume_rounded, const Color(0xFFC88A1E)),
    'seemantham' => (Icons.child_friendly_rounded, const Color(0xFFAD1457)),
    'naming' => (Icons.child_care_rounded, const Color(0xFF4A55A2)),
    'ear_piercing' => (Icons.auto_awesome_rounded, const Color(0xFFD98218)),
    'vehicle_purchase' =>
      (Icons.directions_car_rounded, const Color(0xFF00796B)),
    'bhoomi_pooja' => (Icons.temple_hindu_rounded, const Color(0xFF6D4C41)),
    'business_opening' => (Icons.storefront_rounded, const Color(0xFF1565C0)),
    'property_purchase' =>
      (Icons.description_rounded, const Color(0xFF2E7D32)),
    _ => (Icons.menu_book_rounded, const Color(0xFF5E35B1)),
  };
}
