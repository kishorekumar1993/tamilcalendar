import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/constants/app_strings.dart';
import 'panchangam_emblems.dart';
import 'premium_card.dart';

/// Unified, refined heritage header with route-specific vector emblem,
/// crisp title, and descriptive subtitle.
class HeritageHeader extends ConsumerWidget {
  const HeritageHeader({
    super.key,
    required this.activeRoute,
    this.title,
    this.subtitle,
    this.icon = Icons.spa_rounded,
    this.trailingAction,
  });

  final String activeRoute;
  final String? title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topPadding = MediaQuery.paddingOf(context).top;

    final resolvedTitle = title ?? strings.appTitle;
    final resolvedSubtitle = subtitle ?? strings.appSubtitle;

    final emblemWidget = switch (activeRoute) {
      '/home' => PanchangamEmblem(
          type: PanchangamEmblemType.muhurthamLamp,
          accentColor: cs.primary,
          size: 40,
        ),
      '/calendar' => PanchangamEmblem(
          type: PanchangamEmblemType.calendar,
          accentColor: cs.primary,
          size: 40,
        ),
      '/panchangam' => PanchangamEmblem(
          type: PanchangamEmblemType.panchangamBook,
          accentColor: cs.primary,
          size: 40,
        ),
      '/festivals' => PanchangamEmblem(
          type: PanchangamEmblemType.templeFestivals,
          accentColor: cs.primary,
          size: 40,
        ),
      _ => IconBadge(
          icon: icon,
          color: cs.primary,
          size: 40,
          iconSize: 20,
        ),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 14, 10),
      child: Row(
        children: [
          emblemWidget,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resolvedTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? const Color(0xFFFFE4B5)
                        : const Color(0xFF6B0F17),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  resolvedSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ?trailingAction,
        ],
      ),
    );
  }
}
