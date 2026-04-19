import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// AdMob unit IDs for Parenting Pulse.
///
/// Parenting Pulse uses a TWO-format ad mix (deliberately no interstitials —
/// parents hate mid-task interruptions and it tanks D1 retention):
///   - Banner — bottom of dashboard, hidden once premium
///   - Rewarded — "Watch ad to unlock a second daily tip" and
///                "Watch ad for this week's detailed mood trend"
///
/// Real production unit IDs must be created at https://apps.admob.com for
/// two separate apps (iOS + Android), then pasted below. Until then this
/// uses Google's official TEST IDs so the app runs without crashing.
class AdIds {
  AdIds._();

  // Google's official test IDs — safe in debug builds.
  static const _testBannerAndroid       = 'ca-app-pub-3940256099942544/6300978111';
  static const _testBannerIos           = 'ca-app-pub-3940256099942544/2934735716';
  static const _testRewardedAndroid     = 'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedIos         = 'ca-app-pub-3940256099942544/1712485313';

  // TODO(parentingpulse): replace with real unit IDs from AdMob before release.
  // Publisher prefix for every Ideal AI app: ca-app-pub-4401199263287951
  static const _prodBannerAndroid       = 'ca-app-pub-4401199263287951/XXXXXXXXXX';
  static const _prodBannerIos           = 'ca-app-pub-4401199263287951/XXXXXXXXXX';
  static const _prodRewardedAndroid     = 'ca-app-pub-4401199263287951/XXXXXXXXXX';
  static const _prodRewardedIos         = 'ca-app-pub-4401199263287951/XXXXXXXXXX';

  static bool get _useTest {
    // Until real prod unit IDs are pasted, _prodBanner* still contains XXXXX
    // placeholders — fall back to test IDs so the AdView doesn't throw.
    return kDebugMode || _prodBannerAndroid.contains('XXXXXXXXXX');
  }

  static String get bannerAdUnitId {
    if (_useTest) {
      return Platform.isIOS ? _testBannerIos : _testBannerAndroid;
    }
    return Platform.isIOS ? _prodBannerIos : _prodBannerAndroid;
  }

  static String get rewardedAdUnitId {
    if (_useTest) {
      return Platform.isIOS ? _testRewardedIos : _testRewardedAndroid;
    }
    return Platform.isIOS ? _prodRewardedIos : _prodRewardedAndroid;
  }
}
