// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Juiceling';

  @override
  String get worldsTitle => 'Worlds';

  @override
  String worldsCount(int count) {
    return '$count worlds';
  }

  @override
  String get charge => 'Charge';

  @override
  String unlocksOn(String date) {
    return 'Unlocks $date';
  }

  @override
  String get tiltHint => 'Tilt your phone or drag to play';

  @override
  String get collection_calm => 'Calm';

  @override
  String get collection_cosmos => 'Cosmos';

  @override
  String get collection_retro => 'Retro';

  @override
  String get collection_ocean => 'Ocean';

  @override
  String get collection_forest => 'Forest';

  @override
  String get collection_neon => 'Neon';

  @override
  String get collection_sunset => 'Sunset';

  @override
  String get collection_crystal => 'Crystal';

  @override
  String get collection_mech => 'Mechanica';

  @override
  String get collection_candy => 'Candy';

  @override
  String get collection_mono => 'Mono';

  @override
  String get all => 'All';

  @override
  String get charging => 'Charging';

  @override
  String get notCharging => 'Not charging';

  @override
  String get fullyCharged => 'Fully charged';

  @override
  String fullIn(String time) {
    return 'Full in $time';
  }

  @override
  String durHm(int h, int m) {
    return '$h h $m min';
  }

  @override
  String durM(int m) {
    return '$m min';
  }

  @override
  String get useForCharging => 'Use for charging';

  @override
  String get inUse => 'In use';

  @override
  String get settings => 'Settings';

  @override
  String get autoOpen => 'Open when charger connects';

  @override
  String get autoOpenHint =>
      'Runs a small background service with a notification.';

  @override
  String get overlayPermission => 'Display over other apps';

  @override
  String get overlayHint => 'Without it, a notification opens the show.';

  @override
  String get granted => 'Allowed';

  @override
  String get allow => 'Allow';

  @override
  String get iosAutomationTitle => 'Shortcuts automation';

  @override
  String get openShortcuts => 'Open Shortcuts';

  @override
  String get nightDim => 'Screen dims after';

  @override
  String get nextWorld => 'Next world';

  @override
  String get liveActivity => 'Lock screen card';

  @override
  String get liveActivityHint =>
      'Shows charge level on the lock screen and in the Dynamic Island while charging.';

  @override
  String get iosStep1 => 'Open the Shortcuts app and tap Automation.';

  @override
  String get iosStep2 => 'Tap + and choose Charger.';

  @override
  String get iosStep3 =>
      'Select Is Connected and Run Immediately. Turn off Notify When Run.';

  @override
  String get iosStep4 =>
      'Tap Next, search for Juiceling and pick Charging World (⚡).';

  @override
  String get iosStep5 => 'Done. Plug in your phone to test it.';

  @override
  String get setLiveWallpaper => 'Set as live wallpaper';

  @override
  String get rewardsTitle => 'Healthy charging';

  @override
  String get healthyUnplugsTitle => 'Unplug at 80–90%';

  @override
  String get healthyUnplugsHint =>
      'Unplug between 80% and 90% three times in a row to unlock a new world.';

  @override
  String progressOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get nightsTitle => 'Nights off the charger';

  @override
  String get nightsHint =>
      'Don\'t leave your phone plugged in all night. Every 7 nights in a row unlocks a world.';

  @override
  String nightsCount(int n) {
    return '$n nights';
  }

  @override
  String bestStreak(int n) {
    return 'Best: $n';
  }

  @override
  String get unlockedEarly => 'Unlocked early';

  @override
  String get noRewardsYet => 'Your first reward is on its way.';

  @override
  String get newWorldUnlocked => 'New world unlocked!';

  @override
  String get newWorldBody => 'Thanks to your healthy charging streak.';

  @override
  String get alert80Toggle => 'Notify me at 80%';

  @override
  String get alert80Title => '80% reached';

  @override
  String get alert80Body => 'Unplug now to keep your healthy charging streak.';

  @override
  String get weeklyToggle => 'Weekly summary';

  @override
  String get weeklyTitle => 'Your charging week';

  @override
  String weeklyBody(int healthy, int nights) {
    return 'This week: $healthy healthy unplugs and $nights nights off the charger.';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String get sessionsLabel => 'Charges';

  @override
  String get healthyLabel => 'Healthy';

  @override
  String get nightsLabel => 'Good nights';

  @override
  String get openWorld => 'Open';

  @override
  String get simulate => 'Simulate 3 healthy charges';

  @override
  String get ob1Title => 'Plug in your charger';

  @override
  String get ob1Sub => 'Charging feeds your world. Watch it fill up.';

  @override
  String get ob1Drag => 'Not near a charger? Drag to fill.';

  @override
  String get ob2Title => 'Tilt your phone';

  @override
  String get ob2Sub => 'Every world follows your hand.';

  @override
  String get ob3Title => 'Pick your style';

  @override
  String get ob3Sub => 'You can change it anytime.';

  @override
  String get ob4Title => 'Do you charge overnight?';

  @override
  String get ob4Sub =>
      'Unplug at 80–90% and skip all-night charging to unlock new worlds for free.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ob5Title => 'Stay in the loop';

  @override
  String get ob5Sub => 'A nudge at 80% and a weekly charging summary. No spam.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notNow => 'Not now';

  @override
  String get continueBtn => 'Continue';

  @override
  String get setupTitle => 'Make it automatic';

  @override
  String get setupSubIos =>
      'Set up one Shortcuts automation. Juiceling then opens every time you plug in.';

  @override
  String get setupSubAndroid =>
      'Give Juiceling these permissions so it can open when you plug in.';

  @override
  String get iosS1 => 'Open the Shortcuts app — not Settings.';

  @override
  String get iosS2 => 'Tap Automation at the bottom.';

  @override
  String get iosS3 => 'Tap + and choose Charger.';

  @override
  String get iosS4 => 'Select Is Connected and Run Immediately.';

  @override
  String get iosS5 => 'Add Juiceling\'s Charging World ⚡ action and tap Done.';

  @override
  String get mockAutomation => 'Automation';

  @override
  String get mockCharger => 'Charger';

  @override
  String get mockConnected => 'Is Connected';

  @override
  String get mockRunNow => 'Run Immediately';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get testIt => 'Test it';

  @override
  String get testTitle => 'Unplug, then plug in';

  @override
  String get testSubIos =>
      'Go to the home screen, unplug your phone, then plug it back in. Juiceling should open by itself.';

  @override
  String get testSubAndroid =>
      'Unplug your phone, then plug it back in. Juiceling should open by itself.';

  @override
  String get waiting => 'Waiting for the charger…';

  @override
  String get successTitle => 'It works!';

  @override
  String get successSub =>
      'Juiceling will now greet you every time you charge.';

  @override
  String get done => 'Done';

  @override
  String get didntOpen => 'It didn\'t open';

  @override
  String get troubleTitle => 'Let\'s fix it';

  @override
  String get troubleIos1 =>
      'Make sure you edited the automation in the Shortcuts app, not in Settings.';

  @override
  String get troubleIos2 =>
      'Open the automation: it must not say Disabled, and Run Immediately must be selected.';

  @override
  String get troubleIos3 =>
      'The action must be Juiceling → Charging World. Restart the phone if it still doesn\'t run.';

  @override
  String get troubleAndroid1 => 'Turn on Open when charger connects.';

  @override
  String get troubleAndroid2 =>
      'Allow display over other apps, or tap the notification that appears.';

  @override
  String get troubleAndroid3 =>
      'If your phone closes background apps, turn off battery optimization for Juiceling.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get skip => 'Skip';

  @override
  String get setupAgain => 'Run setup wizard again';

  @override
  String get openShortcutsApp => 'Open Shortcuts';

  @override
  String get paywallTitle => 'Unlock every world';

  @override
  String get feat1 => '110 living worlds that react to charging';

  @override
  String get feat2 => 'Opens by itself when you plug in';

  @override
  String get feat3 => 'New worlds every week';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get mostPopular => 'Most popular';

  @override
  String freeTrialDays(int days) {
    return '$days days free';
  }

  @override
  String perMonth(String price) {
    return '$price/month';
  }

  @override
  String get oneTimePayment => 'One-time payment';

  @override
  String get startTrial => 'Start free trial';

  @override
  String legalTrial(int days, String price) {
    return '$days days free, then $price per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.';
  }

  @override
  String legalYearly(String price) {
    return '$price per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.';
  }

  @override
  String legalMonthly(String price) {
    return '$price per month. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.';
  }

  @override
  String legalLifetime(String price) {
    return 'One-time payment of $price. No subscription.';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use (EULA)';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get restoreDone => 'Your purchases were restored.';

  @override
  String get restoreNone => 'No previous purchases were found.';

  @override
  String get storeUnavailable =>
      'The store isn\'t available right now. Please try again later.';

  @override
  String get purchaseFailed =>
      'The purchase didn\'t go through. You weren\'t charged.';

  @override
  String get debugContinue => 'Continue (debug)';

  @override
  String get proBadge => 'PRO';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionPurchases => 'Purchases';

  @override
  String get sectionAbout => 'About';

  @override
  String get manageSubscription => 'Manage subscription';

  @override
  String get supportFeedback => 'Support & feedback';

  @override
  String get developer => 'Developer';

  @override
  String get appVersion => 'Version';

  @override
  String get automationSetup => 'Automation & lock screen';

  @override
  String get proActive => 'Juiceling Pro is active';

  @override
  String get getPro => 'Get Juiceling Pro';

  @override
  String get watchAdTry => 'Watch an ad, try it for 24 hours';

  @override
  String get adNotReady => 'No ad available right now. Try again in a moment.';

  @override
  String get notifChannel => 'Healthy charging';

  @override
  String get haveCode => 'Have a code?';

  @override
  String get enterCode => 'Enter your code';

  @override
  String get redeemCode => 'Redeem';

  @override
  String get codeInvalid => 'This code is not valid.';
}
