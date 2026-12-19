import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/daily_panchangam_model.dart';
import '../../../../shared/widgets/panchangam_emblems.dart';

/// 3-column × 2-row Panchangam cards with burnished-gold top accent bar,
/// centered vector emblem, bold Tamil value, and transition end-time subtitle.
class PanchangamElementsGrid extends StatelessWidget {
  const PanchangamElementsGrid({
    super.key,
    required this.panchangam,
    required this.strings,
  });

  final DailyPanchangamModel panchangam;
  final AppStrings strings;

  String? _endTimeFor(String type) {
    final nextSr = DateTime.tryParse(panchangam.nextSunrise)?.toUtc();
    for (final ev in panchangam.timelineEvents) {
      if (ev.elementType == type) {
        if (ev.actualEndsAt == null) {
          return strings.isTamil ? 'முழு நாள்' : 'Full day';
        }
        final formatted = DateTimeUtils.formatTime(ev.actualEndsAt);
        if (formatted != '—') {
          final actualEndDt = DateTime.tryParse(ev.actualEndsAt!)?.toUtc();
          final afterNextSr =
              nextSr != null && actualEndDt != null && actualEndDt.isAfter(nextSr);
          if (afterNextSr) {
            return strings.isTamil ? 'நாளை $formatted' : 'Next $formatted';
          }
          return strings.isTamil ? '$formatted வரை' : 'Till $formatted';
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      _ElementItem(
        label: strings.tithi,
        value: panchangam.tithiName,
        sub: _endTimeFor('tithi') ?? panchangam.tithiPaksha,
        emblem: PanchangamEmblemType.tithi,
        accent: cs.primary,
      ),
      _ElementItem(
        label: strings.nakshatram,
        value: panchangam.nakshatraName,
        sub: _endTimeFor('nakshatra') ??
            '${strings.isTamil ? 'பாதம்' : 'Pada'} ${panchangam.nakshatraPada}',
        emblem: PanchangamEmblemType.nakshatram,
        accent: const Color(0xFFD98218),
      ),
      _ElementItem(
        label: strings.yogam,
        value: panchangam.yogaName,
        sub: _endTimeFor('yoga') ?? (strings.isTamil ? 'முழு நாள்' : 'Full day'),
        emblem: PanchangamEmblemType.yogam,
        accent: const Color(0xFF137342),
      ),
      _ElementItem(
        label: strings.karanam,
        value: panchangam.karanaName,
        sub: _endTimeFor('karana') ?? (strings.isTamil ? 'முழு நாள்' : 'Full day'),
        emblem: PanchangamEmblemType.karanam,
        accent: const Color(0xFF4A55A2),
      ),
      _ElementItem(
        label: strings.amirthadiYogam,
        value: panchangam.amirthadiYogam,
        sub: strings.isTamil ? 'முழு நாள்' : 'Full day',
        emblem: PanchangamEmblemType.amirthadiYogam,
        accent: const Color(0xFF00796B),
      ),
      _ElementItem(
        label: strings.chandrashtamam,
        value: panchangam.chandrashtamaRasiName,
        sub: strings.isTamil ? 'இன்று' : 'Today',
        emblem: PanchangamEmblemType.chandrashtamam,
        accent: const Color(0xFF8B1E24),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < items.length; i += 3) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _GoldTopElementCard(item: items[i])),
                const SizedBox(width: 8),
                Expanded(child: _GoldTopElementCard(item: items[i + 1])),
                const SizedBox(width: 8),
                Expanded(child: _GoldTopElementCard(item: items[i + 2])),
              ],
            ),
          ),
          if (i + 3 < items.length) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ElementItem {
  const _ElementItem({
    required this.label,
    required this.value,
    required this.sub,
    required this.emblem,
    required this.accent,
  });

  final String label;
  final String value;
  final String sub;
  final PanchangamEmblemType emblem;
  final Color accent;
}

class _GoldTopElementCard extends StatelessWidget {
  const _GoldTopElementCard({required this.item});

  final _ElementItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1917) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? const Color(0xFF332B27)
              : const Color(0xFFEAE1D5).withValues(alpha: 0.85),
          width: 0.9,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF5C3D1E).withValues(alpha: 0.045),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE5B85B), Color(0xFFC88A1E)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 9, 6, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PanchangamEmblem(
                  type: item.emblem,
                  accentColor: item.accent,
                  size: 32,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.value,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.sub,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
