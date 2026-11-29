import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'remote_flags.dart';

/// Thin Firebase Analytics wrapper. A no-op until the Firebase config files are added.
class Analytics {
  static void log(String name, [Map<String, Object>? params]) {
    if (kDebugMode) debugPrint('analytics: $name ${params ?? ''}');
    if (!RemoteFlags.firebaseReady) return;
    FirebaseAnalytics.instance.logEvent(name: name, parameters: params).ignore();
  }

  static void onboardingStep(int step) => log('onboarding_step', {'step': step});
  static void paywallView(String source) => log('paywall_view', {'source': source});
  static void trialStart(String product) => log('trial_start', {'product': product});
  static void purchase(String product) => log('purchase', {'product': product});
  static void restore(bool success) => log('restore', {'success': success ? 1 : 0});
  static void worldSelect(String id) => log('world_select', {'world': id});
  static void setupTestResult(bool success) => log('setup_test_result', {'success': success ? 1 : 0});
  static void chargeSession(int fromLevel, int toLevel, int minutes) =>
      log('charge_session', {'from': fromLevel, 'to': toLevel, 'minutes': minutes});
  static void rewardUnlock(String id, String via) => log('reward_unlock', {'world': id, 'via': via});
}
