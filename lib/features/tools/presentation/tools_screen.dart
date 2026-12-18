import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/daily_panchangam_model.dart';
import '../../../shared/widgets/premium_card.dart';

/// Useful offline tools: English -> Tamil Date Converter (2026-2029 SQLite),
/// Age Calculator, and Nazhigai <-> Time Converter.
class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  DateTime _convertDate = DateTime(2026, 12, 18);
  DateTime _birthDate = DateTime(1995, 5, 15);
  double _nazhigai = 1.0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(ref.watch(languageProvider));
    final repo = ref.watch(panchangamRepositoryProvider);
    final locationId = ref.watch(selectedLocationIdProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final age = _calculateAge(_birthDate, DateTime.now());
    final minutes = (_nazhigai * 24).round();
    final hoursPart = minutes ~/ 60;
    final minsPart = minutes % 60;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.toolsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          SectionTitle(
            title: strings.isTamil
                ? 'தமிழ் தேதி மாற்றி (2026–2029)'
                : 'English → Tamil Date Converter (2026–2029)',
          ),
          const SizedBox(height: 10),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _convertDate,
                      firstDate: AppConstants.minSupportedDate,
                      lastDate: AppConstants.maxSupportedDate,
                    );
                    if (picked != null) {
                      setState(() => _convertDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(DateTimeUtils.formatDisplayDate(_convertDate)),
                ),
                const SizedBox(height: 12),
                FutureBuilder<DailyPanchangamModel?>(
                  future: repo.getDailyPanchangam(
                    locationId: locationId,
                    date: _convertDate,
                  ),
                  builder: (context, snap) {
                    final day = snap.data;
                    if (day == null) {
                      return const Text('Loading...');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${day.tamilMonthName} ${day.tamilDay}, ${day.tamilYearName} வருடம்',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.weekdayTamil} • ${day.tithiName} (${day.tithiPaksha}) • ${day.nakshatraName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(
            title: strings.isTamil ? 'வயது கணக்கீடு' : 'Age Calculator',
          ),
          const SizedBox(height: 10),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _birthDate,
                      firstDate: DateTime(1920, 1, 1),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _birthDate = picked);
                    }
                  },
                  icon: const Icon(Icons.cake_rounded),
                  label: Text(
                    '${strings.isTamil ? 'பிறந்த தேதி' : 'DOB'}: ${DateTimeUtils.formatDisplayDate(_birthDate)}',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.isTamil
                      ? '${age.$1} ஆண்டுகள், ${age.$2} மாதங்கள், ${age.$3} நாட்கள்'
                      : '${age.$1} Years, ${age.$2} Months, ${age.$3} Days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(
            title: strings.isTamil
                ? 'நாழிகை → நேரம் மாற்றி'
                : 'Nazhigai → Time Converter',
          ),
          const SizedBox(height: 10),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_nazhigai.toStringAsFixed(1)} ${strings.isTamil ? 'நாழிகை' : 'Nazhigai'}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hoursPart > 0
                          ? '$hoursPart hr $minsPart min ($minutes min)'
                          : '$minsPart min',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _nazhigai,
                  min: 0.5,
                  max: 60.0,
                  divisions: 119,
                  onChanged: (v) => setState(() => _nazhigai = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static (int, int, int) _calculateAge(DateTime dob, DateTime now) {
    int years = now.year - dob.year;
    int months = now.month - dob.month;
    int days = now.day - dob.day;
    if (days < 0) {
      months -= 1;
      final prevMonthEnd = DateTime(now.year, now.month, 0);
      days += prevMonthEnd.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    return (years, months, days);
  }
}
