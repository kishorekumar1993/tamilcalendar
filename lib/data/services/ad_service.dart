import 'package:material_ui/material_ui.dart';

/// Abstraction layer for Google AdMob banner placements (Section 9).
/// Ready for `google_mobile_ads` integration during release preparation
/// using test ad unit IDs during development.
abstract class AdService {
  Future<void> initialize();
  String get homeBannerAdUnitId;
  String get calendarBannerAdUnitId;
  String get festivalBannerAdUnitId;
  bool get isEnabled;
}

class PlaceholderAdService implements AdService {
  @override
  bool get isEnabled => false;

  // Official Google AdMob Android Test Banner Ad Unit ID
  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';

  @override
  Future<void> initialize() async {
    // Initialize MobileAds.instance.initialize() when google_mobile_ads is enabled.
  }

  @override
  String get homeBannerAdUnitId => _testBannerId;

  @override
  String get calendarBannerAdUnitId => _testBannerId;

  @override
  String get festivalBannerAdUnitId => _testBannerId;
}

/// Clean non-intrusive banner slot widget that renders nothing when ads are
/// disabled, keeping the UI clean and ready for AdMob drop-in.
class AdBannerSlot extends StatelessWidget {
  const AdBannerSlot({super.key, required this.placementName});

  final String placementName;

  @override
  Widget build(BuildContext context) {
    // Returns empty space until AdMob SDK is enabled for release.
    return const SizedBox.shrink();
  }
}
