import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/daily_panchangam_model.dart';
import 'premium_card.dart';

/// Sleek date navigation bar showing English & Tamil date with prev/next controls.
class CompactDateBar extends ConsumerWidget {
  const CompactDateBar({super.key, required this.panchangam});

  final DailyPanchangamModel panchangam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final canPrev = selectedDate.isAfter(AppConstants.minSupportedDate);
    final canNext = selectedDate.isBefore(AppConstants.maxSupportedDate);

    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          _NavCircleButton(
            icon: Icons.chevron_left_rounded,
            onPressed: canPrev
                ? () => ref.read(selectedDateProvider.notifier).previousDay()
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: AppConstants.minSupportedDate,
                  lastDate: AppConstants.maxSupportedDate,
                );
                if (picked != null) {
                  ref.read(selectedDateProvider.notifier).setDate(picked);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  children: [
                    Text(
                      DateTimeUtils.formatDisplayDate(selectedDate),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${panchangam.tamilMonthName} ${panchangam.tamilDay} • ${panchangam.tamilYearName} • ${panchangam.weekdayTamil}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _NavCircleButton(
            icon: Icons.chevron_right_rounded,
            onPressed: canNext
                ? () => ref.read(selectedDateProvider.notifier).nextDay()
                : null,
          ),
        ],
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  const _NavCircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null
                ? cs.onSurface.withValues(alpha: 0.25)
                : cs.onSurface,
          ),
        ),
      ),
    );
  }
}
