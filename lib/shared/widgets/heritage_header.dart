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

    final bg = theme.scaffoldBackgroundColor;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: isDark ? 0.14 : 0.22,
              child: Image.asset(
                'assets/images/header_gopuram_sunrise.jpg',
                cacheWidth: 720,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.2),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    bg.withValues(alpha: isDark ? 0.35 : 0.2),
                    bg.withValues(alpha: isDark ? 0.72 : 0.65),
                    bg,
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
            ),
          ),
        ),
        Padding(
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
        ),
      ],
    );
  }
}

/// Cohesive AppBar for pushed inside screens matching [HeritageHeader].
class HeritageSubAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HeritageSubAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      leading: onBack != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: onBack,
            )
          : null,
      actions: actions,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFFFFE4B5) : const Color(0xFF6B0F17),
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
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
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
