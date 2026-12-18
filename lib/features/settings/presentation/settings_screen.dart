import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

/// Screen 6: Settings (Language, Theme, Notifications, About Application,
/// and Database Version from SQLite metadata).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final strings = AppStrings(lang);
    final themeMode = ref.watch(themeModeProvider);
    final notifPrefs = ref.watch(notificationPrefsProvider);
    final metadataAsync = ref.watch(dbMetadataProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: HeritageSubAppBar(
        title: strings.settingsTab,
        subtitle: strings.settingsSubtitle,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          SectionTitle(title: strings.language),
          const SizedBox(height: 10),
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
          SectionTitle(title: strings.theme),
          const SizedBox(height: 10),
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
          SectionTitle(title: strings.notifications),
          const SizedBox(height: 10),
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
          SectionTitle(title: strings.aboutApp),
          const SizedBox(height: 10),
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
                  subtitle: Text(
                    strings.isTamil
                        ? 'பதிப்பு 1.0.0 • சென்னை (13.08°N, 80.27°E) குறிப்பு இடம்'
                        : 'Version 1.0.0 • Chennai (13.08°N, 80.27°E) Reference',
                  ),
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
