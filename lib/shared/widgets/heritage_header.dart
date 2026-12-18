import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/observance_classifier.dart';
import 'location_selector_chip.dart';

/// Heritage top header with day-varying temple/moon/festival illustration,
/// lotus-calendar emblem, location selector pill, and quick-switch pills.
class HeritageHeader extends ConsumerWidget {
  const HeritageHeader({
    super.key,
    required this.activeRoute,
    this.trailingAction,
  });

  /// Current route path, e.g. `'/calendar'`, `'/panchangam'`, `'/muhurtham'`, `'/festivals'`.
  final String activeRoute;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final selectedDate = ref.watch(selectedDateProvider);
    final dailyAsync = ref.watch(dailyPanchangamProvider);
    final observances = dailyAsync.asData?.value?.observances ?? const <String>[];
    final headerAsset =
        ObservanceClassifier.headerAssetForDay(selectedDate, observances);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final topPadding = MediaQuery.paddingOf(context).top;

    final navPills = [
      (
        '/calendar',
        strings.calendarTab,
        Icons.calendar_month_rounded,
      ),
      (
        '/panchangam',
        strings.panchangamTab,
        Icons.wb_sunny_outlined,
      ),
      (
        '/muhurtham',
        strings.muhurthamTab,
        Icons.temple_hindu_outlined,
      ),
      (
        '/festivals',
        strings.festivalsTab,
        Icons.local_fire_department_outlined,
      ),
    ];

    return Stack(
      children: [
        // Day-varying temple / moon / festival illustration
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              fit: StackFit.expand,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            ),
            child: Image.asset(
              headerAsset,
              key: ValueKey('header-art-${selectedDate.toIso8601String()}-$headerAsset'),
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.1),
              errorBuilder: (_, _, _) => Container(
                color:
                    isDark ? const Color(0xFF2B1810) : const Color(0xFFF6E6C9),
              ),
            ),
          ),
        ),
        // Soft readability gradient overlay fading into scaffold background
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        scaffoldBg.withValues(alpha: 0.62),
                        scaffoldBg.withValues(alpha: 0.22),
                        scaffoldBg,
                      ]
                    : [
                        const Color(0xFFFAF3E8).withValues(alpha: 0.72),
                        const Color(0xFFFAF3E8).withValues(alpha: 0.10),
                        scaffoldBg,
                      ],
                stops: const [0.0, 0.62, 1.0],
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: topPadding + 156),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 10),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF9E1F28), Color(0xFF6E0F16)],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: const Color(0xFFE9BA59),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6E0F16).withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.spa_rounded,
                      color: Color(0xFFFFE19C),
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.appTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? const Color(0xFFFFE4B5)
                                    : const Color(0xFF5D0F16),
                                letterSpacing: -0.4,
                              ),
                        ),
                        Text(
                          strings.isTamil
                              ? 'தமிழ் நாட்காட்டி • முகூர்த்தம் • விழாக்கள்'
                              : 'Tamil Calendar • Muhurtham • Festivals',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? Colors.white70
                                    : const Color(0xFF6B4C35),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const LocationSelectorChip(),
                  ?trailingAction,
                ],
              ),
              const SizedBox(height: 14),
              // Quick navigation pills row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: navPills.map((pill) {
                    final isActive = activeRoute == pill.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          if (pill.$1 == '/muhurtham') {
                            context.push('/muhurtham');
                          } else {
                            context.go(pill.$1);
                          }
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF8B1720),
                                      Color(0xFF630D14),
                                    ],
                                  )
                                : null,
                            color: isActive
                                ? null
                                : (isDark
                                    ? const Color(0xFF241D1A)
                                    : const Color(0xFFFFFBF4)),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isActive
                                  ? const Color(0xFFE0B152)
                                  : const Color(0xFFDDC9AA),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                pill.$3,
                                size: 16,
                                color: isActive
                                    ? const Color(0xFFFFE19C)
                                    : const Color(0xFF8B1E24),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                pill.$2,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isActive
                                          ? Colors.white
                                          : (isDark
                                              ? Colors.white
                                              : const Color(0xFF3E2719)),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
