import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:parenting_pulse/core/constants/ad_ids.dart';

/// Ad lifecycle for Parenting Pulse.
///
/// Intentionally excludes interstitial — this is a daily-use utility where
/// mid-flow interruptions destroy session length. Revenue comes from:
///   1. A low-key banner at the bottom of the dashboard (free users only).
///   2. Rewarded video behind high-intent unlocks (e.g. "watch for a second
///      daily tip", "see this week's mood trend").
class AdService {
  BannerAd? _bannerAd;
  RewardedAd? _rewardedAd;
  bool _initialized = false;

  bool get initialized => _initialized;
  bool get hasRewardedAd => _rewardedAd != null;

  Future<void> initialize() async {
    if (_initialized) return;
    await MobileAds.instance.initialize();

    // Parenting Pulse targets parents (13+), not children. PG content cap is
    // the sweet spot — we don't want anything jarring in an app used around kids.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: MaxAdContentRating.pg,
      ),
    );

    _initialized = true;
    _loadBanner();
    _loadRewarded();
  }

  /// Returns an embeddable banner widget, or null if no ad is loaded.
  Widget? buildBanner() {
    final ad = _bannerAd;
    if (ad == null) return null;
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }

  // ── Banner ────────────────────────────────────────────────────────────

  void _loadBanner() {
    _bannerAd?.dispose();
    _bannerAd = BannerAd(
      adUnitId: AdIds.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => debugPrint('[AdService] Banner loaded'),
        onAdFailedToLoad: (ad, err) {
          debugPrint('[AdService] Banner failed: ${err.message}');
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  // ── Rewarded ──────────────────────────────────────────────────────────

  Future<void> _loadRewarded() async {
    await RewardedAd.load(
      adUnitId: AdIds.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  /// Show a rewarded ad. [onRewarded] fires only if the user watched to the
  /// reward point. [onUnavailable] fires if no ad is loaded.
  Future<void> showRewardedAd({
    required void Function() onRewarded,
    void Function()? onUnavailable,
  }) async {
    if (_rewardedAd == null) {
      onUnavailable?.call();
      return;
    }
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewarded();
        onUnavailable?.call();
      },
    );
    await _rewardedAd!.show(
      onUserEarnedReward: (_, _) => onRewarded(),
    );
  }

  void dispose() {
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
  }
}
