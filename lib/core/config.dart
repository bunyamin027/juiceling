/// App-wide constants. Replace the placeholder keys before release (see STORE_CHECKLIST.md).
class AppConfig {
  /// RevenueCat public SDK keys (Project settings → API keys).
  static const revenueCatAppleKey = 'appl_JAaBjxWfuZyyuXMpgiKNANSbgRf';
  static const revenueCatGoogleKey = 'goog_MNwFFmLLMyuCYqUVaKcmzgWoaZP';

  /// Entitlement that unlocks everything.
  static const entitlement = 'pro';

  static const privacyUrl = 'https://www.kahramanapp.com/privacy';
  static const eulaUrl = 'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
  static const supportEmail = 'kahramandev01@gmail.com';

  /// Worlds available without Pro when the paywall is closable (Remote Config `paywall_closable`).
  static const freeWorldCount = 3;

  static bool get hasRevenueCatKeys => !revenueCatAppleKey.contains('REPLACE') || !revenueCatGoogleKey.contains('REPLACE');

  /// SHA-256 of 'juiceling:' + code for Android access codes (Play review + gifts).
  /// The codes themselves are kept outside the repo (android-keys/juiceling/access_codes.txt).
  static const accessCodeHashes = {
    'c964029945cd869e0b2a6daa17ff91b95d32e23fa0b96d84a74ec8f057ee1fbd',
    'fd5e90f2aa330c89ce36fdf2ee03caef2c0fee39da65c45c8b17d208f913adc1',
    '528f49ad0573fdd4347b85f775e778e5124bfe124536e766d08478a31e6f7f97',
    'f3d5260fa96771964fce940ec62bbab0f4470f56e32f80fb357287ef751945e1',
  };
}
