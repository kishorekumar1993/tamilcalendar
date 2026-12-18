import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/premium_card.dart';

/// Screen 6: Settings (Language, Default Location, Theme, Notifications,
/// About Application, and Database Version from SQLite metadata).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final strings = AppStrings(lang);
    final themeMode = ref.watch(themeModeProvider);
    final locationsAsync = ref.watch(locationsProvider);
    final selectedLocationId = ref.watch(selectedLocationIdProvider);
    final notifPrefs = ref.watch(notificationPrefsProvider);
    final metadataAsync = ref.watch(dbMetadataProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.settingsTab),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _SectionLabel(strings.language),
          PremiumCard(
            padding: const EdgeInsets.all(14),
            child: SegmentedButton<AppLanguage>(
              segments: const [
                ButtonSegment(
                  value: AppLanguage.tamil,
                  label: Text('தமிழ்'),
                ),
                ButtonSegment(
                  value: AppLanguage.english,
                  label: Text('English'),
                ),
              ],
              selected: {lang},
              onSelectionChanged: (sel) {
                ref.read(languageProvider.notifier).setLanguage(sel.first);
              },
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(strings.defaultLocation),
          PremiumCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: locationsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => ListTile(title: Text('Error: $e')),
              data: (locations) => RadioGroup<int>(
                groupValue: selectedLocationId,
                onChanged: (val) {
                  if (val != null) {
                    ref
                        .read(selectedLocationIdProvider.notifier)
                        .setLocationId(val);
                  }
                },
                child: Column(
                  children: List.generate(locations.length, (i) {
                    final loc = locations[i];
                    return Column(
                      children: [
                        RadioListTile<int>(
                          value: loc.id,
                          title: Text(
                            loc.city,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${loc.latitude.toStringAsFixed(4)}° N, ${loc.longitude.toStringAsFixed(4)}° E • ${loc.timezone}',
                          ),
                        ),
                        if (i < locations.length - 1) const Divider(height: 1),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(strings.theme),
          PremiumCard(
            padding: const EdgeInsets.all(14),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(strings.isTamil ? 'தானியங்கி' : 'System'),
                  icon: const Icon(Icons.brightness_auto_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(strings.isTamil ? 'வெளிச்சம்' : 'Light'),
                  icon: const Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(strings.isTamil ? 'இருள்' : 'Dark'),
                  icon: const Icon(Icons.dark_mode_rounded),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (sel) {
                ref.read(themeModeProvider.notifier).setThemeMode(sel.first);
              },
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(strings.notifications),
          PremiumCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(strings.isTamil
                      ? 'தினசரி பஞ்சாங்கம்'
                      : 'Daily Panchangam Reminder'),
                  value: notifPrefs.dailyReminder,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(dailyReminder: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(strings.upcomingFestivals),
                  value: notifPrefs.upcomingFestivals,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(upcomingFestivals: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(strings.ekadashi),
                  value: notifPrefs.ekadashi,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(ekadashi: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(strings.pradosham),
                  value: notifPrefs.pradosham,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(pradosham: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(strings.pournami),
                  value: notifPrefs.pournami,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(pournami: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(strings.amavasai),
                  value: notifPrefs.amavasai,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .update(notifPrefs.copyWith(amavasai: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel(strings.aboutApp),
          PremiumCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: IconBadge(
                    icon: Icons.info_outline_rounded,
                    color: cs.primary,
                  ),
                  title: Text(
                    strings.appTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Version 1.0.0 • Offline Drik Ganita'),
                ),
                const Divider(height: 1),
                metadataAsync.when(
                  loading: () => const ListTile(title: Text('Loading...')),
                  error: (e, _) => ListTile(title: Text('Metadata error: $e')),
                  data: (meta) => ListTile(
                    leading: IconBadge(
                      icon: Icons.storage_rounded,
                      color: cs.secondary,
                    ),
                    title: Text(
                      strings.databaseVersion,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Schema ${meta['schema_version'] ?? '1.0.0'} • ${meta['calculation'] ?? 'Drik Ganita'} (${meta['ayanamsa'] ?? 'Lahiri'})',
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
