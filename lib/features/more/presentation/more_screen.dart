import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/panchangam_emblems.dart';
import '../../../shared/widgets/premium_card.dart';

/// 5th Bottom Navigation Tab: More & Lifestyle Hub giving 1-tap access
/// to Muhurtham, Daily Spiritual, Personal Reminders, Tools, and Settings.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final cs = Theme.of(context).colorScheme;

    final items = [
      (
        strings.isTamil ? 'சுபமுகூர்த்தம் 2027' : 'Subha Muhurtham 2027',
        strings.isTamil
            ? 'திருமணம் • கிரகப்பிரவேசம் • நிச்சயதார்த்தம்'
            : 'Marriage • Housewarming • Ceremonies',
        '/subha-muhurtham',
        const Color(0xFF8B1E24),
        PanchangamEmblemType.templeFestivals,
        null,
      ),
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
      (
        strings.settingsTab,
        strings.settingsSubtitle,
        '/settings',
        cs.primary,
        null,
        Icons.settings_rounded,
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
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return InkWell(
                  onTap: () => context.push(item.$3),
                  borderRadius: BorderRadius.circular(20),
                  child: PremiumCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        if (item.$5 != null)
                          PanchangamEmblem(
                            type: item.$5!,
                            accentColor: item.$4,
                            size: 44,
                          )
                        else
                          IconBadge(
                            icon: item.$6!,
                            color: item.$4,
                            size: 44,
                            iconSize: 22,
                          ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.$1,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
