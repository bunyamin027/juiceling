import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Remote Config flags with safe local defaults. Works without Firebase configuration files.
class RemoteFlags {
  static final paywallClosable = ValueNotifier<bool>(false);
  static bool firebaseReady = false;

  static Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      firebaseReady = true;
      final rc = FirebaseRemoteConfig.instance;
      await rc.setDefaults(const {'paywall_closable': false, 'admob_rewarded_ios': '', 'admob_rewarded_android': ''});
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 5),
        minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 6),
      ));
      // Use cached values now, refresh in the background for the next launch.
      await rc.activate();
      paywallClosable.value = rc.getBool('paywall_closable');
      rc.fetchAndActivate().then((_) => paywallClosable.value = rc.getBool('paywall_closable')).ignore();
    } catch (e) {
      debugPrint('RemoteFlags: Firebase not configured yet ($e); using defaults.');
    }
  }
}
