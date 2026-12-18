import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/observance_classifier.dart';
import '../../../../data/models/daily_panchangam_model.dart';

/// Flagship Home Hero Card matching the heritage reference:
/// - Day-varying temple artwork fading smoothly into deep crimson
/// - Cream-gold Tamil month + day badge
/// - Labeled Sunrise / Sunset / Moon Rasi bar
/// - Gold-bordered CTA pill button inside the card
class PanchangamHeroCard extends StatelessWidget {
  const PanchangamHeroCard({
    super.key,
    required this.panchangam,
    required this.selectedDate,
    required this.strings,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
    required this.onViewDetails,
  });

  final DailyPanchangamModel panchangam;
  final DateTime selectedDate;
  final AppStrings strings;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onPickDate;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canGoPrev = selectedDate.isAfter(AppConstants.minSupportedDate);
    final canGoNext = selectedDate.isBefore(AppConstants.maxSupportedDate);
    final artwork = ObservanceClassifier.headerAssetForDay(
      selectedDate,
      panchangam.observances,
    );

    final topCrimson =
        isDark ? const Color(0xFF5A141A) : const Color(0xFF8E1822);
    final bottomCrimson =
        isDark ? const Color(0xFF310B0E) : const Color(0xFF5C0D14);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topCrimson, bottomCrimson],
        ),
        border: Border.all(
          color: const Color(0xFFE0B152),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C0D14).withValues(alpha: isDark ? 0.35 : 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 105,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.expand,
                    children: [
                      ...previousChildren,
                      ?currentChild,
                    ],
                  ),
                  child: Image.asset(
                    artwork,
                    key: ValueKey('home-hero-${panchangam.date}-$artwork'),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.15),
                    errorBuilder: (_, _, _) => Container(color: topCrimson),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.transparent,
                        topCrimson,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: InkWell(
                            onTap: onPickDate,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.42),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFFFDE95)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 13,
                                    color: Color(0xFFFFDE95),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    DateTimeUtils.formatDisplayDate(
                                      selectedDate,
                                    ),
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      _DayNavButton(
                        icon: Icons.chevron_left_rounded,
                        onPressed: canGoPrev ? onPreviousDay : null,
                      ),
                      const SizedBox(width: 8),
                      _DayNavButton(
                        icon: Icons.chevron_right_rounded,
                        onPressed: canGoNext ? onNextDay : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Cream-Gold Tamil Month + Day Badge
                    Container(
                      width: 78,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFF5DB), Color(0xFFF3D48A)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              panchangam.tamilMonthName,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF7A121B),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${panchangam.tamilDay}',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              color: const Color(0xFF5D0D14),
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${panchangam.tamilMonthName} மாதம்',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${panchangam.tamilYearName} ஆண்டு • ${panchangam.weekdayTamil}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFFFFDE95),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${panchangam.tithiPaksha} ${panchangam.tithiName}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFFFDE95).withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _HeroStatColumn(
                          icon: Icons.wb_sunny_rounded,
                          label: strings.sunrise,
                          value: DateTimeUtils.formatTime(panchangam.sunrise),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 26,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      Expanded(
                        child: _HeroStatColumn(
                          icon: Icons.wb_twilight_rounded,
                          label: strings.sunset,
                          value: DateTimeUtils.formatTime(panchangam.sunset),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 26,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      Expanded(
                        child: _HeroStatColumn(
                          icon: Icons.nightlight_round,
                          label: strings.moonRasi,
                          value: panchangam.moonRasiName,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Gold-bordered CTA Pill inside the Hero Card
                Center(
                  child: InkWell(
                    onTap: onViewDetails,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9C2029), Color(0xFF6B0F17)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFE9BA59),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 16,
                            color: Color(0xFFFFDE95),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.isTamil
                                ? 'இன்றைய விவரம்'
                                : 'Full Panchangam',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Color(0xFFFFDE95),
                          ),
                        ],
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

class _HeroStatColumn extends StatelessWidget {
  const _HeroStatColumn({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: const Color(0xFFFFDE95)),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 9.5,
                    color: Colors.white.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayNavButton extends StatelessWidget {
  const _DayNavButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: onPressed == null ? 0.15 : 0.42),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null
                ? Colors.white.withValues(alpha: 0.35)
                : const Color(0xFFFFDE95),
          ),
        ),
      ),
    );
  }
}
