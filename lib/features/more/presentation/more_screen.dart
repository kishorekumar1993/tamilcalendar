import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/panchangam_emblems.dart';
import '../../../shared/widgets/premium_card.dart';

/// 5th Bottom Navigation Tab: High-class Lifestyle & Tools Hub with a
/// Subha Muhurtham 2027 spotlight banner, 2-column feature grid, and Settings.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final gridItems = [
      (
        strings.muhurthamTitle,
        strings.muhurthamSubtitle,
        '/muhurtham',
        const Color(0xFF00796B),
        PanchangamEmblemType.muhurthamLamp,
        null,
      ),
      (
        strings.spiritualTitle,
        strings.spiritualSubtitle,
        '/spiritual',
        const Color(0xFF8B1E24),
        PanchangamEmblemType.panchangamBook,
        null,
      ),
      (
        strings.remindersTitle,
        strings.remindersSubtitle,
        '/reminders',
        const Color(0xFFC88A1E),
        null,
        Icons.event_note_rounded,
      ),
      (
        strings.toolsTitle,
        strings.toolsSubtitle,
        '/tools',
        const Color(0xFF4A55A2),
        null,
        Icons.calculate_rounded,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          HeritageHeader(
            activeRoute: '/more',
            title: strings.moreTitle,
            subtitle: strings.moreSubtitle,
            icon: Icons.grid_view_rounded,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              children: [
                // Featured Spotlight Card: Subha Muhurtham 2027
                InkWell(
                  onTap: () => context.push('/subha-muhurtham'),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? const [Color(0xFF5A141A), Color(0xFF2D0A0D)]
                            : const [Color(0xFF8B1620), Color(0xFF5A0B12)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFE0B152),
                        width: 1.1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF540B11)
                              .withValues(alpha: isDark ? 0.35 : 0.2),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const PanchangamEmblem(
                          type: PanchangamEmblemType.templeFestivals,
                          accentColor: Color(0xFFFFDE95),
                          size: 48,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.isTamil
                                    ? 'சுபமுகூர்த்தம் 2027'
                                    : 'Subha Muhurtham 2027',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                strings.isTamil
                                    ? 'திருமணம் • கிரகப்பிரவேசம் • சுப நாட்கள்'
                                    : 'Marriage • Housewarming • Auspicious Dates',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFFFFDE95),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFFFDE95),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SectionTitle(
                  title: strings.isTamil
                      ? 'பஞ்சாங்கம் & சேவைகள்'
                      : 'Panchangam & Services',
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < gridItems.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _MoreGridTile(
                          title: gridItems[i].$1,
                          subtitle: gridItems[i].$2,
                          accent: gridItems[i].$4,
                          emblem: gridItems[i].$5,
                          icon: gridItems[i].$6,
                          onTap: () => context.push(gridItems[i].$3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MoreGridTile(
                          title: gridItems[i + 1].$1,
                          subtitle: gridItems[i + 1].$2,
                          accent: gridItems[i + 1].$4,
                          emblem: gridItems[i + 1].$5,
                          icon: gridItems[i + 1].$6,
                          onTap: () => context.push(gridItems[i + 1].$3),
                        ),
                      ),
                    ],
                  ),
                  if (i + 2 < gridItems.length) const SizedBox(height: 10),
                ],
                const SizedBox(height: 18),
                SectionTitle(
                  title: strings.isTamil ? 'விருப்பங்கள்' : 'Preferences',
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => context.push('/settings'),
                  borderRadius: BorderRadius.circular(20),
                  child: PremiumCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: Icons.settings_rounded,
                          color: cs.primary,
                          size: 42,
                          iconSize: 21,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.settingsTab,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                strings.settingsSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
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

class _MoreGridTile extends StatelessWidget {
  const _MoreGridTile({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.emblem,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final PanchangamEmblemType? emblem;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: PremiumCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (emblem != null)
                  PanchangamEmblem(
                    type: emblem!,
                    accentColor: accent,
                    size: 40,
                  )
                else
                  IconBadge(
                    icon: icon!,
                    color: accent,
                    size: 40,
                    iconSize: 20,
                  ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
