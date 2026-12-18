import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/personal_reminder_model.dart';
import '../../../shared/widgets/heritage_header.dart';
import '../../../shared/widgets/premium_card.dart';

const _kRemindersPrefKey = 'personal_reminders_v1';

class PersonalRemindersNotifier extends Notifier<List<PersonalReminderModel>> {
  @override
  List<PersonalReminderModel> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return PersonalReminderModel.decodeList(prefs.getString(_kRemindersPrefKey));
  }

  Future<void> addReminder(PersonalReminderModel item) async {
    final next = [...state, item]..sort((a, b) => a.dateIso.compareTo(b.dateIso));
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kRemindersPrefKey, PersonalReminderModel.encodeList(next));
  }

  Future<void> removeReminder(String id) async {
    final next = state.where((r) => r.id != id).toList(growable: false);
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kRemindersPrefKey, PersonalReminderModel.encodeList(next));
  }
}

final personalRemindersProvider =
    NotifierProvider<PersonalRemindersNotifier, List<PersonalReminderModel>>(
  PersonalRemindersNotifier.new,
);

/// Screen 7: Personal Calendar & Reminders (Birthdays, Anniversaries, Thithi,
/// Family Functions, and Custom Events).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings(ref.watch(languageProvider));
    final reminders = ref.watch(personalRemindersProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: HeritageSubAppBar(
        title: strings.remindersTitle,
        subtitle: strings.remindersSubtitle,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDialog(context, ref, strings),
        icon: const Icon(Icons.add_rounded),
        label: Text(strings.isTamil ? 'நினைவூட்டல் சேர்' : 'Add Reminder'),
      ),
      body: reminders.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconBadge(
                      icon: Icons.event_note_rounded,
                      color: cs.primary,
                      size: 64,
                      iconSize: 32,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.isTamil
                          ? 'தனிப்பட்ட நினைவூட்டல்கள் எதுவும் இல்லை'
                          : 'No personal reminders saved yet',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.remindersSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
              itemCount: reminders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final item = reminders[idx];
                final parsed = DateTimeUtils.parseIsoDate(item.dateIso);
                final color = _colorForCategory(item.category);
                return PremiumCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: _iconForCategory(item.category),
                        color: color,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${DateTimeUtils.formatDisplayDate(parsed)}'
                              '${item.tamilDateNote != null ? ' • ${item.tamilDateNote}' : ''}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: cs.error,
                        ),
                        onPressed: () => ref
                            .read(personalRemindersProvider.notifier)
                            .removeReminder(item.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _openAddDialog(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) async {
    final titleController = TextEditingController();
    var selectedDate = ref.read(selectedDateProvider);
    var category = ReminderCategory.birthday;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(strings.isTamil ? 'புதிய நினைவூட்டல்' : 'New Reminder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: strings.isTamil ? 'விவரம்' : 'Event Title',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReminderCategory>(
                initialValue: category,
                decoration: InputDecoration(
                  labelText: strings.isTamil ? 'வகை' : 'Category',
                  border: const OutlineInputBorder(),
                ),
                items: ReminderCategory.values.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(_labelForCategory(c, strings.isTamil)),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => category = v);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: AppConstants.minSupportedDate,
                    lastDate: AppConstants.maxSupportedDate,
                  );
                  if (picked != null) {
                    setState(() => selectedDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded),
                label: Text(DateTimeUtils.formatDisplayDate(selectedDate)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(strings.isTamil ? 'ரத்து' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                final repo = ref.read(panchangamRepositoryProvider);
                final day = await repo.getDailyPanchangam(
                  locationId: ref.read(selectedLocationIdProvider),
                  date: selectedDate,
                );
                final tamilNote = day != null
                    ? '${day.tamilMonthName} ${day.tamilDay} (${day.tithiName})'
                    : null;
                await ref.read(personalRemindersProvider.notifier).addReminder(
                      PersonalReminderModel(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title,
                        dateIso: DateTimeUtils.toIsoDate(selectedDate),
                        category: category,
                        tamilDateNote: tamilNote,
                      ),
                    );
                if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              },
              child: Text(strings.isTamil ? 'சேமி' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  static String _labelForCategory(ReminderCategory c, bool isTamil) {
    return switch (c) {
      ReminderCategory.birthday => isTamil ? 'பிறந்தநாள்' : 'Birthday',
      ReminderCategory.anniversary =>
        isTamil ? 'திருமண நாள்' : 'Wedding Anniversary',
      ReminderCategory.thithi => isTamil ? 'திதி நினைவூட்டல்' : 'Thithi Reminder',
      ReminderCategory.familyFunction =>
        isTamil ? 'குடும்ப விழா' : 'Family Function',
      ReminderCategory.custom => isTamil ? 'மற்றவை' : 'Custom',
    };
  }

  static IconData _iconForCategory(ReminderCategory c) {
    return switch (c) {
      ReminderCategory.birthday => Icons.cake_rounded,
      ReminderCategory.anniversary => Icons.favorite_rounded,
      ReminderCategory.thithi => Icons.spa_rounded,
      ReminderCategory.familyFunction => Icons.groups_rounded,
      ReminderCategory.custom => Icons.event_rounded,
    };
  }

  static Color _colorForCategory(ReminderCategory c) {
    return switch (c) {
      ReminderCategory.birthday => const Color(0xFFD98218),
      ReminderCategory.anniversary => const Color(0xFF8B1E24),
      ReminderCategory.thithi => const Color(0xFF4A55A2),
      ReminderCategory.familyFunction => const Color(0xFF137342),
      ReminderCategory.custom => const Color(0xFF00796B),
    };
  }
}
