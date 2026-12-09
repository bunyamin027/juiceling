import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Juiceling'**
  String get appTitle;

  /// No description provided for @worldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Worlds'**
  String get worldsTitle;

  /// No description provided for @worldsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} worlds'**
  String worldsCount(int count);

  /// No description provided for @charge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get charge;

  /// No description provided for @unlocksOn.
  ///
  /// In en, this message translates to:
  /// **'Unlocks {date}'**
  String unlocksOn(String date);

  /// No description provided for @tiltHint.
  ///
  /// In en, this message translates to:
  /// **'Tilt your phone or drag to play'**
  String get tiltHint;

  /// No description provided for @collection_calm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get collection_calm;

  /// No description provided for @collection_cosmos.
  ///
  /// In en, this message translates to:
  /// **'Cosmos'**
  String get collection_cosmos;

  /// No description provided for @collection_retro.
  ///
  /// In en, this message translates to:
  /// **'Retro'**
  String get collection_retro;

  /// No description provided for @collection_ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get collection_ocean;

  /// No description provided for @collection_forest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get collection_forest;

  /// No description provided for @collection_neon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get collection_neon;

  /// No description provided for @collection_sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get collection_sunset;

  /// No description provided for @collection_crystal.
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get collection_crystal;

  /// No description provided for @collection_mech.
  ///
  /// In en, this message translates to:
  /// **'Mechanica'**
  String get collection_mech;

  /// No description provided for @collection_candy.
  ///
  /// In en, this message translates to:
  /// **'Candy'**
  String get collection_candy;

  /// No description provided for @collection_mono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get collection_mono;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @charging.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get charging;

  /// No description provided for @notCharging.
  ///
  /// In en, this message translates to:
  /// **'Not charging'**
  String get notCharging;

  /// No description provided for @fullyCharged.
  ///
  /// In en, this message translates to:
  /// **'Fully charged'**
  String get fullyCharged;

  /// No description provided for @fullIn.
  ///
  /// In en, this message translates to:
  /// **'Full in {time}'**
  String fullIn(String time);

  /// No description provided for @durHm.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durHm(int h, int m);

  /// No description provided for @durM.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durM(int m);

  /// No description provided for @useForCharging.
  ///
  /// In en, this message translates to:
  /// **'Use for charging'**
  String get useForCharging;

  /// No description provided for @inUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get inUse;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @autoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open when charger connects'**
  String get autoOpen;

  /// No description provided for @autoOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Runs a small background service with a notification.'**
  String get autoOpenHint;

  /// No description provided for @overlayPermission.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get overlayPermission;

  /// No description provided for @overlayHint.
  ///
  /// In en, this message translates to:
  /// **'Without it, a notification opens the show.'**
  String get overlayHint;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get granted;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @iosAutomationTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts automation'**
  String get iosAutomationTitle;

  /// No description provided for @openShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get openShortcuts;

  /// No description provided for @nightDim.
  ///
  /// In en, this message translates to:
  /// **'Screen dims after'**
  String get nightDim;

  /// No description provided for @nextWorld.
  ///
  /// In en, this message translates to:
  /// **'Next world'**
  String get nextWorld;

  /// No description provided for @liveActivity.
  ///
  /// In en, this message translates to:
  /// **'Lock screen card'**
  String get liveActivity;

  /// No description provided for @liveActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Shows charge level on the lock screen and in the Dynamic Island while charging.'**
  String get liveActivityHint;

  /// No description provided for @iosStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the Shortcuts app and tap Automation.'**
  String get iosStep1;

  /// No description provided for @iosStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap + and choose Charger.'**
  String get iosStep2;

  /// No description provided for @iosStep3.
  ///
  /// In en, this message translates to:
  /// **'Select Is Connected and Run Immediately. Turn off Notify When Run.'**
  String get iosStep3;

  /// No description provided for @iosStep4.
  ///
  /// In en, this message translates to:
  /// **'Tap Next, search for Juiceling and pick Charging World (⚡).'**
  String get iosStep4;

  /// No description provided for @iosStep5.
  ///
  /// In en, this message translates to:
  /// **'Done. Plug in your phone to test it.'**
  String get iosStep5;

  /// No description provided for @setLiveWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Set as live wallpaper'**
  String get setLiveWallpaper;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Healthy charging'**
  String get rewardsTitle;

  /// No description provided for @healthyUnplugsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unplug at 80–90%'**
  String get healthyUnplugsTitle;

  /// No description provided for @healthyUnplugsHint.
  ///
  /// In en, this message translates to:
  /// **'Unplug between 80% and 90% three times in a row to unlock a new world.'**
  String get healthyUnplugsHint;

  /// No description provided for @progressOf.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String progressOf(int done, int total);

  /// No description provided for @nightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nights off the charger'**
  String get nightsTitle;

  /// No description provided for @nightsHint.
  ///
  /// In en, this message translates to:
  /// **'Don\'t leave your phone plugged in all night. Every 7 nights in a row unlocks a world.'**
  String get nightsHint;

  /// No description provided for @nightsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} nights'**
  String nightsCount(int n);

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best: {n}'**
  String bestStreak(int n);

  /// No description provided for @unlockedEarly.
  ///
  /// In en, this message translates to:
  /// **'Unlocked early'**
  String get unlockedEarly;

  /// No description provided for @noRewardsYet.
  ///
  /// In en, this message translates to:
  /// **'Your first reward is on its way.'**
  String get noRewardsYet;

  /// No description provided for @newWorldUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New world unlocked!'**
  String get newWorldUnlocked;

  /// No description provided for @newWorldBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks to your healthy charging streak.'**
  String get newWorldBody;

  /// No description provided for @alert80Toggle.
  ///
  /// In en, this message translates to:
  /// **'Notify me at 80%'**
  String get alert80Toggle;

  /// No description provided for @alert80Title.
  ///
  /// In en, this message translates to:
  /// **'80% reached'**
  String get alert80Title;

  /// No description provided for @alert80Body.
  ///
  /// In en, this message translates to:
  /// **'Unplug now to keep your healthy charging streak.'**
  String get alert80Body;

  /// No description provided for @weeklyToggle.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get weeklyToggle;

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your charging week'**
  String get weeklyTitle;

  /// No description provided for @weeklyBody.
  ///
  /// In en, this message translates to:
  /// **'This week: {healthy} healthy unplugs and {nights} nights off the charger.'**
  String weeklyBody(int healthy, int nights);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @sessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get sessionsLabel;

  /// No description provided for @healthyLabel.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthyLabel;

  /// No description provided for @nightsLabel.
  ///
  /// In en, this message translates to:
  /// **'Good nights'**
  String get nightsLabel;

  /// No description provided for @openWorld.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openWorld;

  /// No description provided for @simulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate 3 healthy charges'**
  String get simulate;

  /// No description provided for @ob1Title.
  ///
  /// In en, this message translates to:
  /// **'Plug in your charger'**
  String get ob1Title;

  /// No description provided for @ob1Sub.
  ///
  /// In en, this message translates to:
  /// **'Charging feeds your world. Watch it fill up.'**
  String get ob1Sub;

  /// No description provided for @ob1Drag.
  ///
  /// In en, this message translates to:
  /// **'Not near a charger? Drag to fill.'**
  String get ob1Drag;

  /// No description provided for @ob2Title.
  ///
  /// In en, this message translates to:
  /// **'Tilt your phone'**
  String get ob2Title;

  /// No description provided for @ob2Sub.
  ///
  /// In en, this message translates to:
  /// **'Every world follows your hand.'**
  String get ob2Sub;

  /// No description provided for @ob3Title.
  ///
  /// In en, this message translates to:
  /// **'Pick your style'**
  String get ob3Title;

  /// No description provided for @ob3Sub.
  ///
  /// In en, this message translates to:
  /// **'You can change it anytime.'**
  String get ob3Sub;

  /// No description provided for @ob4Title.
  ///
  /// In en, this message translates to:
  /// **'Do you charge overnight?'**
  String get ob4Title;

  /// No description provided for @ob4Sub.
  ///
  /// In en, this message translates to:
  /// **'Unplug at 80–90% and skip all-night charging to unlock new worlds for free.'**
  String get ob4Sub;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ob5Title.
  ///
  /// In en, this message translates to:
  /// **'Stay in the loop'**
  String get ob5Title;

  /// No description provided for @ob5Sub.
  ///
  /// In en, this message translates to:
  /// **'A nudge at 80% and a weekly charging summary. No spam.'**
  String get ob5Sub;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it automatic'**
  String get setupTitle;

  /// No description provided for @setupSubIos.
  ///
  /// In en, this message translates to:
  /// **'Set up one Shortcuts automation. Juiceling then opens every time you plug in.'**
  String get setupSubIos;

  /// No description provided for @setupSubAndroid.
  ///
  /// In en, this message translates to:
  /// **'Give Juiceling these permissions so it can open when you plug in.'**
  String get setupSubAndroid;

  /// No description provided for @iosS1.
  ///
  /// In en, this message translates to:
  /// **'Open the Shortcuts app — not Settings.'**
  String get iosS1;

  /// No description provided for @iosS2.
  ///
  /// In en, this message translates to:
  /// **'Tap Automation at the bottom.'**
  String get iosS2;

  /// No description provided for @iosS3.
  ///
  /// In en, this message translates to:
  /// **'Tap + and choose Charger.'**
  String get iosS3;

  /// No description provided for @iosS4.
  ///
  /// In en, this message translates to:
  /// **'Select Is Connected and Run Immediately.'**
  String get iosS4;

  /// No description provided for @iosS5.
  ///
  /// In en, this message translates to:
  /// **'Add Juiceling\'s Charging World ⚡ action and tap Done.'**
  String get iosS5;

  /// No description provided for @mockAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get mockAutomation;

  /// No description provided for @mockCharger.
  ///
  /// In en, this message translates to:
  /// **'Charger'**
  String get mockCharger;

  /// No description provided for @mockConnected.
  ///
  /// In en, this message translates to:
  /// **'Is Connected'**
  String get mockConnected;

  /// No description provided for @mockRunNow.
  ///
  /// In en, this message translates to:
  /// **'Run Immediately'**
  String get mockRunNow;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @testIt.
  ///
  /// In en, this message translates to:
  /// **'Test it'**
  String get testIt;

  /// No description provided for @testTitle.
  ///
  /// In en, this message translates to:
  /// **'Unplug, then plug in'**
  String get testTitle;

  /// No description provided for @testSubIos.
  ///
  /// In en, this message translates to:
  /// **'Go to the home screen, unplug your phone, then plug it back in. Juiceling should open by itself.'**
  String get testSubIos;

  /// No description provided for @testSubAndroid.
  ///
  /// In en, this message translates to:
  /// **'Unplug your phone, then plug it back in. Juiceling should open by itself.'**
  String get testSubAndroid;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the charger…'**
  String get waiting;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'It works!'**
  String get successTitle;

  /// No description provided for @successSub.
  ///
  /// In en, this message translates to:
  /// **'Juiceling will now greet you every time you charge.'**
  String get successSub;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @didntOpen.
  ///
  /// In en, this message translates to:
  /// **'It didn\'t open'**
  String get didntOpen;

  /// No description provided for @troubleTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s fix it'**
  String get troubleTitle;

  /// No description provided for @troubleIos1.
  ///
  /// In en, this message translates to:
  /// **'Make sure you edited the automation in the Shortcuts app, not in Settings.'**
  String get troubleIos1;

  /// No description provided for @troubleIos2.
  ///
  /// In en, this message translates to:
  /// **'Open the automation: it must not say Disabled, and Run Immediately must be selected.'**
  String get troubleIos2;

  /// No description provided for @troubleIos3.
  ///
  /// In en, this message translates to:
  /// **'The action must be Juiceling → Charging World. Restart the phone if it still doesn\'t run.'**
  String get troubleIos3;

  /// No description provided for @troubleAndroid1.
  ///
  /// In en, this message translates to:
  /// **'Turn on Open when charger connects.'**
  String get troubleAndroid1;

  /// No description provided for @troubleAndroid2.
  ///
  /// In en, this message translates to:
  /// **'Allow display over other apps, or tap the notification that appears.'**
  String get troubleAndroid2;

  /// No description provided for @troubleAndroid3.
  ///
  /// In en, this message translates to:
  /// **'If your phone closes background apps, turn off battery optimization for Juiceling.'**
  String get troubleAndroid3;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @setupAgain.
  ///
  /// In en, this message translates to:
  /// **'Run setup wizard again'**
  String get setupAgain;

  /// No description provided for @openShortcutsApp.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get openShortcutsApp;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock every world'**
  String get paywallTitle;

  /// No description provided for @feat1.
  ///
  /// In en, this message translates to:
  /// **'110 living worlds that react to charging'**
  String get feat1;

  /// No description provided for @feat2.
  ///
  /// In en, this message translates to:
  /// **'Opens by itself when you plug in'**
  String get feat2;

  /// No description provided for @feat3.
  ///
  /// In en, this message translates to:
  /// **'New worlds every week'**
  String get feat3;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get mostPopular;

  /// No description provided for @freeTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days free'**
  String freeTrialDays(int days);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String perMonth(String price);

  /// No description provided for @oneTimePayment.
  ///
  /// In en, this message translates to:
  /// **'One-time payment'**
  String get oneTimePayment;

  /// No description provided for @startTrial.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get startTrial;

  /// No description provided for @legalTrial.
  ///
  /// In en, this message translates to:
  /// **'{days} days free, then {price} per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.'**
  String legalTrial(int days, String price);

  /// No description provided for @legalYearly.
  ///
  /// In en, this message translates to:
  /// **'{price} per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.'**
  String legalYearly(String price);

  /// No description provided for @legalMonthly.
  ///
  /// In en, this message translates to:
  /// **'{price} per month. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage or cancel in your account settings.'**
  String legalMonthly(String price);

  /// No description provided for @legalLifetime.
  ///
  /// In en, this message translates to:
  /// **'One-time payment of {price}. No subscription.'**
  String legalLifetime(String price);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use (EULA)'**
  String get termsOfUse;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your purchases were restored.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases were found.'**
  String get restoreNone;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available right now. Please try again later.'**
  String get storeUnavailable;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. You weren\'t charged.'**
  String get purchaseFailed;

  /// No description provided for @debugContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue (debug)'**
  String get debugContinue;

  /// No description provided for @proBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get sectionPurchases;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get manageSubscription;

  /// No description provided for @supportFeedback.
  ///
  /// In en, this message translates to:
  /// **'Support & feedback'**
  String get supportFeedback;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get appVersion;

  /// No description provided for @automationSetup.
  ///
  /// In en, this message translates to:
  /// **'Automation & lock screen'**
  String get automationSetup;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Juiceling Pro is active'**
  String get proActive;

  /// No description provided for @getPro.
  ///
  /// In en, this message translates to:
  /// **'Get Juiceling Pro'**
  String get getPro;

  /// No description provided for @watchAdTry.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad, try it for 24 hours'**
  String get watchAdTry;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'No ad available right now. Try again in a moment.'**
  String get adNotReady;

  /// No description provided for @notifChannel.
  ///
  /// In en, this message translates to:
  /// **'Healthy charging'**
  String get notifChannel;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a code?'**
  String get haveCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get enterCode;

  /// No description provided for @redeemCode.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeemCode;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid.'**
  String get codeInvalid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'de', 'en', 'fr', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
