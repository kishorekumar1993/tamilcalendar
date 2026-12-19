import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/observance_classifier.dart';
import '../../../../data/models/daily_panchangam_model.dart';

/// Flagship Home Hero Card with seamless temple artwork fade, subtle mandala
/// watermark, real-time auspicious/inauspicious status pill, and Tamil date badge.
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
        isDark ? const Color(0xFF5A141A) : const Color(0xFF8B1620);
    final bottomCrimson =
        isDark ? const Color(0xFF2D0A0D) : const Color(0xFF540B11);

    final liveStatus = _computeLiveStatus(DateTime.now(), panchangam, strings);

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
            color: const Color(0xFF540B11).withValues(alpha: isDark ? 0.38 : 0.26),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle mandala watermark in bottom-right of maroon card
          Positioned(
            right: -34,
            bottom: -34,
            child: IgnorePointer(
              child: SizedBox(
                width: 170,
                height: 170,
                child: CustomPaint(
                  painter: _MandalaWatermarkPainter(
                    color: const Color(0xFFFFDE95).withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 108,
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
                        cacheWidth: 720,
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
                            Colors.black.withValues(alpha: 0.28),
                            Colors.transparent,
                            topCrimson.withValues(alpha: 0.65),
                            topCrimson,
                          ],
                          stops: const [0.0, 0.38, 0.78, 1.0],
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
                                    color: Colors.black.withValues(alpha: 0.44),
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
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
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
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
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
                    if (liveStatus != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: liveStatus.$2.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: liveStatus.$2.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: liveStatus.$2,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              liveStatus.$1,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (panchangam.observances.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: panchangam.observances.take(3).map((obs) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0B152)
                                  .withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFDE95)
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 12,
                                  color: Color(0xFFFFDE95),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  obs,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              const Color(0xFFFFDE95).withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _HeroStatColumn(
                              icon: Icons.wb_sunny_rounded,
                              label: strings.sunrise,
                              value:
                                  DateTimeUtils.formatTime(panchangam.sunrise),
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
                              value:
                                  DateTimeUtils.formatTime(panchangam.sunset),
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
        ],
      ),
    );
  }

  static (String, Color)? _computeLiveStatus(
    DateTime now,
    DailyPanchangamModel p,
    AppStrings strings,
  ) {
    final todayIso = DateTimeUtils.toIsoDate(now);
    if (p.date != todayIso) return null;

    const green = Color(0xFF5CE092);
    const red = Color(0xFFFF8A80);
    const gold = Color(0xFFFFD54F);

    if (DateTimeUtils.isWithinWindow(now, p.rahuKalamStart, p.rahuKalamEnd)) {
      return (
        strings.isTamil
            ? 'இப்போது: ${strings.rahuKalam}'
            : 'Now: ${strings.rahuKalam}',
        red,
      );
    }
    if (DateTimeUtils.isWithinWindow(
        now, p.yamagandamStart, p.yamagandamEnd)) {
      return (
        strings.isTamil
            ? 'இப்போது: ${strings.yamagandam}'
            : 'Now: ${strings.yamagandam}',
        red,
      );
    }
    if (DateTimeUtils.isWithinWindow(now, p.kuligaiStart, p.kuligaiEnd)) {
      return (
        strings.isTamil
            ? 'இப்போது: ${strings.kuligai}'
            : 'Now: ${strings.kuligai}',
        red,
      );
    }
    if (DateTimeUtils.isWithinWindow(now, p.abhijitStart, p.abhijitEnd)) {
      return (
        strings.isTamil
            ? 'இப்போது: ${strings.abhijitMuhurtham}'
            : 'Now: ${strings.abhijitMuhurtham}',
        green,
      );
    }
    if (DateTimeUtils.isWithinWindow(
        now, p.brahmaMuhurthamStart, p.brahmaMuhurthamEnd)) {
      return (
        strings.isTamil
            ? 'இப்போது: ${strings.brahmaMuhurtham}'
            : 'Now: ${strings.brahmaMuhurtham}',
        green,
      );
    }
    return (
      strings.isTamil ? 'இப்போது: சாதாரண நேரம்' : 'Now: Normal Period',
      gold,
    );
  }
}

class _MandalaWatermarkPainter extends CustomPainter {
  _MandalaWatermarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final r in [0.22, 0.34, 0.45]) {
      canvas.drawCircle(center, size.width * r, paint);
    }
    const petals = 12;
    for (int i = 0; i < petals; i++) {
      final angle = (2 * math.pi / petals) * i;
      final p1 = Offset(
        center.dx + size.width * 0.22 * math.cos(angle),
        center.dy + size.width * 0.22 * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + size.width * 0.45 * math.cos(angle),
        center.dy + size.width * 0.45 * math.sin(angle),
      );
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MandalaWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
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
