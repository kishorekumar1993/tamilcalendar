import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/constants/app_strings.dart';

/// Deep maroon-crimson bottom navigation bar with saffron-gold active pill
/// and generous SafeArea padding so Tamil labels never clip.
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
        strings.calendarTab,
      ),
      (
        Icons.auto_stories_outlined,
        Icons.auto_stories_rounded,
        strings.panchangamTab,
      ),
      (
        Icons.star_outline_rounded,
        Icons.star_rounded,
        strings.festivalsTab,
      ),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, strings.moreTab),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF83161F), Color(0xFF540B11)],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFFE0B152).withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          boxShadow: const [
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
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final selected = navigationShell.currentIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(selectedDateProvider.notifier).goToToday();
                      ref
                          .read(calendarMonthProvider.notifier)
                          .goToCurrentMonth();
                      navigationShell.goBranch(
                        i,
                        initialLocation: true,
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFE06D22), Color(0xFFB33816)],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(14),
                        border: selected
                            ? Border.all(
                                color: const Color(0xFFFFD885)
                                    .withValues(alpha: 0.65),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.$2 : item.$1,
                            size: 21,
                            color: selected
                                ? Colors.white
                                : const Color(0xFFFFE19C),
                          ),
                          const SizedBox(height: 3),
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
                                    height: 1.25,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: Colors.white,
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
