import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'pro.dart';
import 'remote_flags.dart';

/// Rewarded ads only: shown when `paywall_closable` is on and the user is not Pro. No interstitials.
/// Consent order: UMP (GDPR) → ATT (iOS) → MobileAds.initialize.
class Ads {
  static const _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  static const _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';

  static bool _started = false;
  static RewardedAd? _ad;
  static bool _loading = false;

  /// True when a rewarded ad may be offered right now.
  static bool get enabled => RemoteFlags.paywallClosable.value && !Pro.instance.unlocked;

  static bool get ready => _ad != null;

  /// Call once at startup; starts the SDK only when ads can actually be shown.
  static void init() {
    void maybeStart() {
      if (enabled) start();
    }

    RemoteFlags.paywallClosable.addListener(maybeStart);
    maybeStart();
  }

  static Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _consent();
      if (Platform.isIOS) {
        final s = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (s == TrackingStatus.notDetermined) {
          await Future<void>.delayed(const Duration(milliseconds: 600));
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      }
      await MobileAds.instance.initialize();
      _load();
    } catch (e) {
      debugPrint('Ads: start failed ($e)');
    }
  }

  static Future<void> _consent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => done.complete()),
      (_) => done.complete(),
    );
    return done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
  }

  static String get _unitId {
    final key = Platform.isIOS ? 'admob_rewarded_ios' : 'admob_rewarded_android';
    final fallback = Platform.isIOS ? _testRewardedIos : _testRewardedAndroid;
    if (kDebugMode || !RemoteFlags.firebaseReady) return fallback;
    final v = FirebaseRemoteConfig.instance.getString(key);
    return v.isEmpty ? fallback : v;
  }

  static void _load() {
    if (_loading || _ad != null || !enabled) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
        },
        onAdFailedToLoad: (e) {
          _loading = false;
          debugPrint('Ads: load failed ${e.code} ${e.message}');
        },
      ),
    );
  }

  /// Shows a rewarded ad; completes with true when the reward was earned.
  static Future<bool> showRewarded() async {
    if (!enabled) return false;
    if (!_started) await start();
    final ad = _ad;
    if (ad == null) {
      _load();
      return false;
    }
    _ad = null;
    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!result.isCompleted) result.complete(earned);
        _load();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!result.isCompleted) result.complete(false);
        _load();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return result.future;
  }
}
