import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/observance_classifier.dart';
import '../../../../data/models/observance_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Card showing upcoming festivals/observances from SQLite with semantic badges.
class UpcomingFestivalsCard extends StatelessWidget {
  const UpcomingFestivalsCard({
    super.key,
    required this.observances,
    required this.strings,
    required this.onSelectDate,
  });

  final List<ObservanceModel> observances;
  final AppStrings strings;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (observances.isEmpty) {
      return const SizedBox.shrink();
    }

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.celebration_rounded, size: 18, color: cs.secondary),
              const SizedBox(width: 8),
              Text(
                strings.upcomingFestivals,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(observances.length, (i) {
            final obs = observances[i];
            final badgeColor = ObservanceClassifier.colorFor(obs.name);
            return Column(
              children: [
                InkWell(
                  onTap: () =>
                      onSelectDate(DateTimeUtils.parseIsoDate(obs.date)),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            DateTimeUtils.formatShortDate(obs.date),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: badgeColor,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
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
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (obs.tamilMonthName != null &&
                                  obs.tamilDay != null)
                                Text(
                                  '${obs.tamilMonthName} ${obs.tamilDay} • ${obs.tithiName ?? ''}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          ObservanceClassifier.iconFor(obs.name),
                          size: 18,
                          color: badgeColor,
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < observances.length - 1) const Divider(height: 6),
              ],
            );
          }),
        ],
      ),
    );
  }
}
