import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/subha_muhurtham_model.dart';
import '../../../shared/widgets/premium_card.dart';

/// Dedicated Subha Muhurtham 2027 screen showing 11 occasion categories
/// (Marriage, Housewarming, Engagement, Seemantham, Naming, Ear Piercing,
/// Vehicle Purchase, Bhoomi Pooja, Business Opening, Property, Aksharabhyasam)
/// and occasion-specific auspicious dates joined with daily Panchangam.
class SubhaMuhurthamScreen extends ConsumerWidget {
  const SubhaMuhurthamScreen({super.key, this.initialSlug});

  final String? initialSlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final catsAsync = ref.watch(muhurthamCategoriesProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.isTamil ? 'சுபமுகூர்த்தம் 2027' : 'Subha Muhurtham 2027',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFFFE4B5)
                        : const Color(0xFF6B0F17),
                  ),
            ),
            Text(
              strings.isTamil
                  ? 'சுப காரியங்கள் & முகூர்த்த நாட்கள்'
                  : 'Auspicious Dates & Ceremonies',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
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
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (categories) {
          if (initialSlug != null) {
            final match = categories.where((c) => c.slug == initialSlug);
            if (match.isNotEmpty) {
              return _OccasionDatesView(
                category: match.first,
                strings: strings,
              );
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              PremiumCard(
                accentBorderColor:
                    const Color(0xFFC88A1E).withValues(alpha: 0.4),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.info_outline_rounded,
                      color: Color(0xFFC88A1E),
                      size: 36,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        strings.isTamil
                            ? 'வாக்கிய மற்றும் திருக்கணித (Drik) முறைகளில் நாட்கள் மாறுபடலாம். இவை பொது வழிகாட்டல் நாட்கள் மட்டுமே.'
                            : 'Vakya and Drik traditions differ in dates. Reference dates only, not personalized recommendations.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < categories.length; i += 2) ...[
                Row(
                  children: [
                    Expanded(
                      child: _CategoryTile(
                        category: categories[i],
                        isTamil: strings.isTamil,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              appBar: AppBar(
                                title: Text(
                                  strings.isTamil
                                      ? categories[i].nameTa
                                      : categories[i].nameEn,
                                ),
                              ),
                              body: _OccasionDatesView(
                                category: categories[i],
                                strings: strings,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: i + 1 < categories.length
                          ? _CategoryTile(
                              category: categories[i + 1],
                              isTamil: strings.isTamil,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => Scaffold(
                                    appBar: AppBar(
                                      title: Text(
                                        strings.isTamil
                                            ? categories[i + 1].nameTa
                                            : categories[i + 1].nameEn,
                                      ),
                                    ),
                                    body: _OccasionDatesView(
                                      category: categories[i + 1],
                                      strings: strings,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                if (i + 2 < categories.length) const SizedBox(height: 10),
              ],
            ],
          );
        },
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
    final (icon, color) = _metaForSlug(category.slug);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: PremiumCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: icon, color: color, size: 38, iconSize: 19),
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

  static (IconData, Color) _metaForSlug(String slug) {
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
      'business_opening' =>
        (Icons.storefront_rounded, const Color(0xFF1565C0)),
      'property_purchase' =>
        (Icons.description_rounded, const Color(0xFF2E7D32)),
      _ => (Icons.menu_book_rounded, const Color(0xFF5E35B1)),
    };
  }
}

class _OccasionDatesView extends ConsumerWidget {
  const _OccasionDatesView({
    required this.category,
    required this.strings,
  });

  final MuhurthamCategoryModel category;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datesAsync = ref.watch(muhurthamDatesProvider(category.slug));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (icon, color) = _CategoryTile._metaForSlug(category.slug);

    return datesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (dates) {
        if (dates.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PremiumCard(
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
                    const SizedBox(height: 12),
                    Text(
                      strings.isTamil
                          ? category.descriptionTa
                          : category.descriptionEn,
                      style: theme.textTheme.bodyMedium,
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

        final grouped = <String, List<MuhurthamDateModel>>{};
        for (final d in dates) {
          grouped.putIfAbsent(d.date.substring(0, 7), () => []).add(d);
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          itemCount: grouped.length + 1,
          itemBuilder: (context, idx) {
            if (idx == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PremiumCard(
                  accentBorderColor: color.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(icon: icon, color: color, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${category.tradition} • ${dates.length} ${strings.isTamil ? 'நாட்கள்' : 'Dates'}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.isTamil
                            ? category.descriptionTa
                            : category.descriptionEn,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final ym = grouped.keys.elementAt(idx - 1);
            final items = grouped[ym]!;
            final monthHeader =
                DateFormat('MMMM yyyy').format(DateTimeUtils.parseIsoDate('$ym-01'));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Text(
                    monthHeader,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.primary,
                    ),
                  ),
                ),
                ...items.map((item) {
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
                        padding: const EdgeInsets.all(14),
                        borderRadius: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        parsed.day.toString().padLeft(2, '0'),
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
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
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${DateTimeUtils.formatDisplayDate(parsed)}'
                                        '${item.weekdayTamil != null ? ' • ${item.weekdayTamil}' : ''}',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (item.tamilMonthName != null)
                                        Text(
                                          '${item.tamilMonthName} ${item.tamilDay ?? ''} • ${item.nakshatraName ?? ''} • ${item.tithiName ?? ''}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: cs.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (item.rahuKalamStart != null &&
                                item.abhijitStart != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${strings.abhijitMuhurtham}: ${DateTimeUtils.formatTimeRange(item.abhijitStart, item.abhijitEnd)}  •  ${strings.rahuKalam}: ${DateTimeUtils.formatTimeRange(item.rahuKalamStart, item.rahuKalamEnd)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text(
                              strings.isTamil ? item.reasonTa : item.reasonEn,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}
