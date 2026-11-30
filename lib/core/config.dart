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
}
