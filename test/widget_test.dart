import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamilcalendar/app/providers/app_providers.dart';
import 'package:tamilcalendar/core/theme/app_theme.dart';
import 'package:tamilcalendar/data/models/daily_panchangam_model.dart';
import 'package:tamilcalendar/data/models/location_model.dart';
import 'package:tamilcalendar/data/models/observance_model.dart';
import 'package:tamilcalendar/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('HomeScreen renders daily Panchangam details',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    const sampleDay = DailyPanchangamModel(
      locationId: 1,
      date: '2026-12-18',
      weekdayIndex: 4,
      weekdayTamil: 'வெள்ளிக்கிழமை',
      tamilYearName: 'பராபவ',
      tamilYearCycleIndex: 40,
      tamilMonthName: 'மார்கழி',
      tamilMonthNumber: 9,
      tamilDay: 3,
      sunrise: '2026-12-18T06:24:23+05:30',
      sunset: '2026-12-18T17:46:23+05:30',
      nextSunrise: '2026-12-19T06:24:54+05:30',
      moonrise: '2026-12-18T12:42:11+05:30',
      moonset: '2026-12-18T00:30:05+05:30',
      tithiName: 'நவமி',
      tithiPaksha: 'வளர்பிறை',
      tithiNumber: 9,
      tithiIndex: 8,
      nakshatraName: 'உத்திரட்டாதி',
      nakshatraNumber: 26,
      nakshatraIndex: 25,
      nakshatraPada: 3,
      yogaName: 'வியதீபாதம்',
      yogaNumber: 17,
      karanaName: 'பாலவம்',
      karanaNumber: 17,
      moonRasiName: 'மீனம்',
      moonRasiNumber: 12,
      sunRasiName: 'தனுசு',
      sunRasiNumber: 9,
      amirthadiYogam: 'சித்த யோகம்',
      chandrashtamaRasiName: 'சிம்மம்',
      chandrashtamaRasiNumber: 5,
      rahuKalamStart: '2026-12-18T10:40:08+05:30',
      rahuKalamEnd: '2026-12-18T12:05:23+05:30',
      yamagandamStart: '2026-12-18T14:55:53+05:30',
      yamagandamEnd: '2026-12-18T16:21:08+05:30',
      kuligaiStart: '2026-12-18T07:49:38+05:30',
      kuligaiEnd: '2026-12-18T09:14:53+05:30',
      abhijitStart: '2026-12-18T11:42:39+05:30',
      abhijitEnd: '2026-12-18T12:28:07+05:30',
      brahmaMuhurthamStart: '2026-12-18T04:48:23+05:30',
      brahmaMuhurthamEnd: '2026-12-18T05:36:23+05:30',
      observances: ['நவமி'],
    );

    const locations = [
      LocationModel(
        id: 1,
        city: 'Chennai',
        timezone: 'Asia/Kolkata',
        latitude: 13.0827,
        longitude: 80.2707,
        altitude: 6.0,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationsProvider.overrideWith((ref) async => locations),
          dailyPanchangamProvider.overrideWith((ref) async => sampleDay),
          upcomingObservancesProvider.overrideWith(
            (ref) async => const <ObservanceModel>[],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('மார்கழி'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('உத்திரட்டாதி'), findsOneWidget);
    expect(find.text('வியதீபாதம்'), findsOneWidget);
    expect(find.text('பாலவம்'), findsOneWidget);

    final verticalScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    ).first;

    await tester.scrollUntilVisible(
      find.text('06:24 AM'),
      200,
      scrollable: verticalScrollable,
    );
    expect(find.text('06:24 AM'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('10:40 AM – 12:05 PM'),
      200,
      scrollable: verticalScrollable,
    );
    expect(find.text('10:40 AM – 12:05 PM'), findsOneWidget);
  });
}
