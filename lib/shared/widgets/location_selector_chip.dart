import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/location_model.dart';

/// Refined location selector pill used in AppBars across screens.
class LocationSelectorChip extends ConsumerWidget {
  const LocationSelectorChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsProvider);
    final selected = ref.watch(selectedLocationProvider);
    final locations = locationsAsync.asData?.value ?? const <LocationModel>[];
    if (locations.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return PopupMenuButton<LocationModel>(
      tooltip: 'Select Location',
      initialValue: selected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (loc) =>
          ref.read(selectedLocationIdProvider.notifier).setLocationId(loc.id),
      itemBuilder: (context) => locations
          .map(
            (loc) => PopupMenuItem<LocationModel>(
              value: loc,
              child: Row(
                children: [
                  Icon(
                    loc.id == selected?.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    loc.city,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on_rounded, size: 15, color: cs.primary),
            const SizedBox(width: 5),
            Text(
              selected?.city ?? locations.first.city,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 17,
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
