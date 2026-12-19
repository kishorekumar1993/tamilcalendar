import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/observance_classifier.dart';
import '../../../../data/models/observance_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Card showing upcoming festivals/observances with per-festival thumbnails
/// and calendar-sheet date badges.
class UpcomingFestivalsCard extends StatelessWidget {
  const UpcomingFestivalsCard({
    super.key,
    required this.observances,
    required this.strings,
    required this.onSelectDate,
    this.maxItems,
    this.onViewAll,
  });

  final List<ObservanceModel> observances;
  final AppStrings strings;
  final ValueChanged<DateTime> onSelectDate;
  final int? maxItems;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (observances.isEmpty) {
      return const SizedBox.shrink();
    }

    final visible = maxItems != null && observances.length > maxItems!
        ? observances.take(maxItems!).toList()
        : observances;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: strings.upcomingFestivals,
          trailing: onViewAll == null
              ? null
              : InkWell(
                  onTap: onViewAll,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.allFestivals,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: cs.primary,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1917) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF332B27)
                  : const Color(0xFFEAE1D5).withValues(alpha: 0.85),
              width: 0.9,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF5C3D1E).withValues(alpha: 0.045),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
          ...List.generate(visible.length, (i) {
            final obs = visible[i];
            final badgeColor = ObservanceClassifier.colorFor(obs.name);
            final parsed = DateTimeUtils.parseIsoDate(obs.date);
            final dayNum = parsed.day.toString().padLeft(2, '0');
            final monthShort = DateFormat('MMM').format(parsed).toUpperCase();

            return Column(
              children: [
                InkWell(
                  onTap: () => onSelectDate(parsed),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            ObservanceClassifier.assetForObservance(obs.name),
                            width: 46,
                            height: 46,
                            cacheWidth: 160,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 46,
                              height: 46,
                              color: badgeColor.withValues(alpha: 0.14),
                              child: Icon(
                                ObservanceClassifier.iconFor(obs.name),
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                obs.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (obs.tamilMonthName != null &&
                                  obs.tamilDay != null)
                                Text(
                                  '${obs.tamilMonthName} ${obs.tamilDay} • ${obs.tithiName ?? ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 44,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                dayNum,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: badgeColor,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
                                monthShort,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 9.5,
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
                ),
                if (i < visible.length - 1) const Divider(height: 6),
              ],
            );
          }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
