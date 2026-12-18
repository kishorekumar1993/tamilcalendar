import 'dart:convert';

import 'timeline_event_model.dart';

/// Represents a time window parsed from `raw_json` (Nalla Neram, Gowri, etc.).
class TimeSlotModel {
  const TimeSlotModel({
    required this.start,
    required this.end,
    this.label,
    this.isAuspicious = true,
  });

  final String start;
  final String end;
  final String? label;
  final bool isAuspicious;
}

/// Complete daily Panchangam record from `daily_panchangam` joined with
/// `observances` and `timeline_events`, plus `raw_json` timings.
class DailyPanchangamModel {
  const DailyPanchangamModel({
    required this.locationId,
    required this.date,
    required this.weekdayIndex,
    required this.weekdayTamil,
    required this.tamilYearName,
    required this.tamilYearCycleIndex,
    required this.tamilMonthName,
    required this.tamilMonthNumber,
    required this.tamilDay,
    required this.sunrise,
    required this.sunset,
    required this.nextSunrise,
    this.moonrise,
    this.moonset,
    required this.tithiName,
    required this.tithiPaksha,
    required this.tithiNumber,
    required this.tithiIndex,
    required this.nakshatraName,
    required this.nakshatraNumber,
    required this.nakshatraIndex,
    required this.nakshatraPada,
    required this.yogaName,
    required this.yogaNumber,
    required this.karanaName,
    required this.karanaNumber,
    required this.moonRasiName,
    required this.moonRasiNumber,
    required this.sunRasiName,
    required this.sunRasiNumber,
    required this.amirthadiYogam,
    required this.chandrashtamaRasiName,
    required this.chandrashtamaRasiNumber,
    required this.rahuKalamStart,
    required this.rahuKalamEnd,
    required this.yamagandamStart,
    required this.yamagandamEnd,
    required this.kuligaiStart,
    required this.kuligaiEnd,
    required this.abhijitStart,
    required this.abhijitEnd,
    required this.brahmaMuhurthamStart,
    required this.brahmaMuhurthamEnd,
    this.observances = const [],
    this.timelineEvents = const [],
    this.nallaNeram = const [],
    this.gowriNallaNeram = const [],
    this.durMuhurtham = const [],
    this.varjyam = const [],
    this.shoolamDirection,
    this.shoolamPariharam,
  });

  final int locationId;
  final String date;
  final int weekdayIndex;
  final String weekdayTamil;
  final String tamilYearName;
  final int tamilYearCycleIndex;
  final String tamilMonthName;
  final int tamilMonthNumber;
  final int tamilDay;
  final String sunrise;
  final String sunset;
  final String nextSunrise;
  final String? moonrise;
  final String? moonset;
  final String tithiName;
  final String tithiPaksha;
  final int tithiNumber;
  final int tithiIndex;
  final String nakshatraName;
  final int nakshatraNumber;
  final int nakshatraIndex;
  final int nakshatraPada;
  final String yogaName;
  final int yogaNumber;
  final String karanaName;
  final int karanaNumber;
  final String moonRasiName;
  final int moonRasiNumber;
  final String sunRasiName;
  final int sunRasiNumber;
  final String amirthadiYogam;
  final String chandrashtamaRasiName;
  final int chandrashtamaRasiNumber;
  final String rahuKalamStart;
  final String rahuKalamEnd;
  final String yamagandamStart;
  final String yamagandamEnd;
  final String kuligaiStart;
  final String kuligaiEnd;
  final String abhijitStart;
  final String abhijitEnd;
  final String brahmaMuhurthamStart;
  final String brahmaMuhurthamEnd;
  final List<String> observances;
  final List<TimelineEventModel> timelineEvents;
  final List<TimeSlotModel> nallaNeram;
  final List<TimeSlotModel> gowriNallaNeram;
  final List<TimeSlotModel> durMuhurtham;
  final List<TimeSlotModel> varjyam;
  final String? shoolamDirection;
  final String? shoolamPariharam;

  factory DailyPanchangamModel.fromMap(
    Map<String, Object?> map, {
    List<String> observances = const [],
    List<TimelineEventModel> timelineEvents = const [],
  }) {
    final nallaNeram = <TimeSlotModel>[];
    final gowriNallaNeram = <TimeSlotModel>[];
    final durMuhurtham = <TimeSlotModel>[];
    final varjyam = <TimeSlotModel>[];
    String? shoolamDir;
    String? shoolamPari;

    final rawJsonStr = map['raw_json'] as String?;
    if (rawJsonStr != null && rawJsonStr.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJsonStr);
        if (decoded is Map<String, dynamic>) {
          final timings = decoded['day_timings'];
          if (timings is Map<String, dynamic>) {
            final nn = timings['nalla_neram'];
            if (nn is List) {
              for (final slot in nn) {
                if (slot is Map<String, dynamic> &&
                    slot['is_net_auspicious'] == true &&
                    slot['start'] is String &&
                    slot['end'] is String) {
                  nallaNeram.add(TimeSlotModel(
                    start: slot['start'] as String,
                    end: slot['end'] as String,
                    isAuspicious: true,
                  ));
                }
              }
            }

            final dur = timings['dur_muhurtham'];
            if (dur is List) {
              for (final slot in dur) {
                if (slot is Map<String, dynamic> &&
                    slot['start'] is String &&
                    slot['end'] is String) {
                  durMuhurtham.add(TimeSlotModel(
                    start: slot['start'] as String,
                    end: slot['end'] as String,
                    isAuspicious: false,
                  ));
                }
              }
            }

            final varj = timings['varjyam'];
            if (varj is List) {
              for (final slot in varj) {
                if (slot is Map<String, dynamic> &&
                    slot['start'] is String &&
                    slot['end'] is String) {
                  varjyam.add(TimeSlotModel(
                    start: slot['start'] as String,
                    end: slot['end'] as String,
                    label: slot['nakshatram'] as String?,
                    isAuspicious: false,
                  ));
                }
              }
            }

            final gowri = timings['gowri_panchangam'];
            if (gowri is Map<String, dynamic>) {
              final daySlots = gowri['net_auspicious_day_slots'] ?? gowri['day'];
              if (daySlots is List) {
                for (final slot in daySlots) {
                  if (slot is Map<String, dynamic> &&
                      slot['is_net_auspicious'] == true &&
                      slot['start'] is String &&
                      slot['end'] is String) {
                    gowriNallaNeram.add(TimeSlotModel(
                      start: slot['start'] as String,
                      end: slot['end'] as String,
                      label: slot['name'] as String?,
                      isAuspicious: true,
                    ));
                  }
                }
              }
            }
          }

          final shoolam = decoded['shoolam'];
          if (shoolam is Map<String, dynamic>) {
            shoolamDir = shoolam['direction'] as String?;
            shoolamPari = shoolam['pariharam'] as String?;
          }
        }
      } catch (_) {
        // Safely ignore malformed optional raw_json
      }
    }

    return DailyPanchangamModel(
      locationId: (map['location_id'] as num).toInt(),
      date: map['date'] as String,
      weekdayIndex: (map['weekday_index'] as num).toInt(),
      weekdayTamil: map['weekday_tamil'] as String,
      tamilYearName: map['tamil_year_name'] as String,
      tamilYearCycleIndex: (map['tamil_year_cycle_index'] as num).toInt(),
      tamilMonthName: map['tamil_month_name'] as String,
      tamilMonthNumber: (map['tamil_month_number'] as num).toInt(),
      tamilDay: (map['tamil_day'] as num).toInt(),
      sunrise: map['sunrise'] as String,
      sunset: map['sunset'] as String,
      nextSunrise: map['next_sunrise'] as String,
      moonrise: map['moonrise'] as String?,
      moonset: map['moonset'] as String?,
      tithiName: map['tithi_name'] as String,
      tithiPaksha: map['tithi_paksha'] as String,
      tithiNumber: (map['tithi_number'] as num).toInt(),
      tithiIndex: (map['tithi_index'] as num).toInt(),
      nakshatraName: map['nakshatra_name'] as String,
      nakshatraNumber: (map['nakshatra_number'] as num).toInt(),
      nakshatraIndex: (map['nakshatra_index'] as num).toInt(),
      nakshatraPada: (map['nakshatra_pada'] as num).toInt(),
      yogaName: map['yoga_name'] as String,
      yogaNumber: (map['yoga_number'] as num).toInt(),
      karanaName: map['karana_name'] as String,
      karanaNumber: (map['karana_number'] as num).toInt(),
      moonRasiName: map['moon_rasi_name'] as String,
      moonRasiNumber: (map['moon_rasi_number'] as num).toInt(),
      sunRasiName: map['sun_rasi_name'] as String,
      sunRasiNumber: (map['sun_rasi_number'] as num).toInt(),
      amirthadiYogam: map['amirthadi_yogam'] as String,
      chandrashtamaRasiName: map['chandrashtama_rasi_name'] as String,
      chandrashtamaRasiNumber:
          (map['chandrashtama_rasi_number'] as num).toInt(),
      rahuKalamStart: map['rahu_kalam_start'] as String,
      rahuKalamEnd: map['rahu_kalam_end'] as String,
      yamagandamStart: map['yamagandam_start'] as String,
      yamagandamEnd: map['yamagandam_end'] as String,
      kuligaiStart: map['kuligai_start'] as String,
      kuligaiEnd: map['kuligai_end'] as String,
      abhijitStart: map['abhijit_start'] as String,
      abhijitEnd: map['abhijit_end'] as String,
      brahmaMuhurthamStart: map['brahma_muhurtham_start'] as String,
      brahmaMuhurthamEnd: map['brahma_muhurtham_end'] as String,
      observances: observances,
      timelineEvents: timelineEvents,
      nallaNeram: nallaNeram,
      gowriNallaNeram: gowriNallaNeram,
      durMuhurtham: durMuhurtham,
      varjyam: varjyam,
      shoolamDirection: shoolamDir,
      shoolamPariharam: shoolamPari,
    );
  }
}
