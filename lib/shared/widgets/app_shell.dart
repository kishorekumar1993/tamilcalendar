import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/constants/app_strings.dart';

/// Deep maroon-crimson bottom navigation bar with a warm cream-gold active pill
/// and SafeArea handling so it never clips or overflows on gesture-nav devices.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));

    final items = [
      (Icons.home_outlined, Icons.home_rounded, strings.homeTab),
      (
        Icons.calendar_month_outlined,
        Icons.calendar_month_rounded,
        strings.calendarTab
      ),
      (
        Icons.auto_stories_outlined,
        Icons.auto_stories_rounded,
        strings.panchangamTab
      ),
      (
        Icons.celebration_outlined,
        Icons.celebration_rounded,
        strings.festivalsTab
      ),
      (Icons.settings_outlined, Icons.settings_rounded, strings.settingsTab),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7D141D), Color(0xFF4F0A10)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final selected = navigationShell.currentIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      navigationShell.goBranch(
                        i,
                        initialLocation: i == navigationShell.currentIndex,
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFF2CF), Color(0xFFF3D48A)],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.$2 : item.$1,
                            size: 21,
                            color: selected
                                ? const Color(0xFF7A121B)
                                : const Color(0xFFFFE19C),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.$3,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? const Color(0xFF5D0D14)
                                        : Colors.white.withValues(alpha: 0.92),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
