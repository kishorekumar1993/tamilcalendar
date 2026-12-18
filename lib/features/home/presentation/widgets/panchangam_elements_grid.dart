import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/premium_card.dart';

/// 2x2 grid showing Tithi, Nakshatram, Yogam, and Karana with squircle icon badges.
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
        subtitle: panchangam.tithiPaksha,
        icon: Icons.brightness_3_rounded,
        accent: cs.primary,
      ),
      _ElementItem(
        label: strings.nakshatram,
        value: panchangam.nakshatraName,
        subtitle: '${strings.pada} ${panchangam.nakshatraPada}',
        icon: Icons.stars_rounded,
        accent: cs.secondary,
      ),
      _ElementItem(
        label: strings.yogam,
        value: panchangam.yogaName,
        subtitle: panchangam.amirthadiYogam,
        icon: Icons.spa_rounded,
        accent: const Color(0xFF137342),
      ),
      _ElementItem(
        label: strings.karanam,
        value: panchangam.karanaName,
        subtitle: panchangam.moonRasiName,
        icon: Icons.timelapse_rounded,
        accent: const Color(0xFF4A55A2),
      ),
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.42,
      ),
      itemBuilder: (context, index) => _ElementCard(item: items[index]),
    );
  }
}

class _ElementItem {
  const _ElementItem({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
}

class _ElementCard extends StatelessWidget {
  const _ElementCard({required this.item});

  final _ElementItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconBadge(
                icon: item.icon,
                color: item.accent,
                size: 30,
                iconSize: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Text(
            item.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: item.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
