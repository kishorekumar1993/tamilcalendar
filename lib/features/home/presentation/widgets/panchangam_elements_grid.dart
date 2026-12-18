import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/panchangam_emblems.dart';
import '../../../../shared/widgets/premium_card.dart';

/// Compact 2-column horizontal cards showing Tithi, Nakshatram, Yogam, Karana,
/// Amirthadi Yogam, and Chandrashtamam with bespoke vector emblems.
class PanchangamElementsGrid extends StatelessWidget {
  const PanchangamElementsGrid({
    super.key,
    required this.panchangam,
    required this.strings,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      _ElementItem(
        label: strings.tithi,
        value: panchangam.tithiName,
        emblem: PanchangamEmblemType.tithi,
        accent: cs.primary,
      ),
      _ElementItem(
        label: strings.nakshatram,
        value: panchangam.nakshatraName,
        emblem: PanchangamEmblemType.nakshatram,
        accent: const Color(0xFFD98218),
      ),
      _ElementItem(
        label: strings.yogam,
        value: panchangam.yogaName,
        emblem: PanchangamEmblemType.yogam,
        accent: const Color(0xFF137342),
      ),
      _ElementItem(
        label: strings.karanam,
        value: panchangam.karanaName,
        emblem: PanchangamEmblemType.karanam,
        accent: const Color(0xFF4A55A2),
      ),
      _ElementItem(
        label: strings.amirthadiYogam,
        value: panchangam.amirthadiYogam,
        emblem: PanchangamEmblemType.amirthadiYogam,
        accent: const Color(0xFF00796B),
      ),
      _ElementItem(
        label: strings.chandrashtamam,
        value: panchangam.chandrashtamaRasiName,
        emblem: PanchangamEmblemType.chandrashtamam,
        accent: const Color(0xFF8B1E24),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: _HorizontalElementCard(item: items[i])),
              const SizedBox(width: 10),
              Expanded(child: _HorizontalElementCard(item: items[i + 1])),
            ],
          ),
          if (i + 2 < items.length) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ElementItem {
  const _ElementItem({
    required this.label,
    required this.value,
    required this.emblem,
    required this.accent,
  });

  final String label;
  final String value;
  final PanchangamEmblemType emblem;
  final Color accent;
}

class _HorizontalElementCard extends StatelessWidget {
  const _HorizontalElementCard({required this.item});

  final _ElementItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      borderRadius: 16,
      child: Row(
        children: [
          PanchangamEmblem(
            type: item.emblem,
            accentColor: item.accent,
            size: 40,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: item.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.value,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: item.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
