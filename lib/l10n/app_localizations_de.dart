// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Juiceling';

  @override
  String get worldsTitle => 'Welten';

  @override
  String worldsCount(int count) {
    return '$count Welten';
  }

  @override
  String get charge => 'Ladung';

  @override
  String unlocksOn(String date) {
    return 'Verfügbar ab $date';
  }

  @override
  String get tiltHint => 'Neig dein Handy oder zieh mit dem Finger';

  @override
  String get collection_calm => 'Ruhe';

  @override
  String get collection_cosmos => 'Kosmos';

  @override
  String get collection_retro => 'Retro';

  @override
  String get collection_ocean => 'Ozean';

  @override
  String get collection_forest => 'Wald';

  @override
  String get collection_neon => 'Neon';

  @override
  String get collection_sunset => 'Abendrot';

  @override
  String get collection_crystal => 'Kristall';

  @override
  String get collection_mech => 'Mechanik';

  @override
  String get collection_candy => 'Bonbon';

  @override
  String get collection_mono => 'Mono';

  @override
  String get all => 'Alle';

  @override
  String get charging => 'Lädt';

  @override
  String get notCharging => 'Lädt nicht';

  @override
  String get fullyCharged => 'Voll geladen';

  @override
  String fullIn(String time) {
    return 'Voll in $time';
  }

  @override
  String durHm(int h, int m) {
    return '$h Std. $m Min.';
  }

  @override
  String durM(int m) {
    return '$m Min.';
  }

  @override
  String get useForCharging => 'Beim Laden verwenden';

  @override
  String get inUse => 'Aktiv';

  @override
  String get settings => 'Einstellungen';

  @override
  String get autoOpen => 'Beim Anstecken öffnen';

  @override
  String get autoOpenHint =>
      'Läuft als kleiner Hintergrunddienst mit Mitteilung.';

  @override
  String get overlayPermission => 'Über anderen Apps einblenden';

  @override
  String get overlayHint =>
      'Ohne diese Erlaubnis öffnet eine Mitteilung die Show.';

  @override
  String get granted => 'Erlaubt';

  @override
  String get allow => 'Erlauben';

  @override
  String get iosAutomationTitle => 'Kurzbefehle-Automation';

  @override
  String get openShortcuts => 'Kurzbefehle öffnen';

  @override
  String get nightDim => 'Bildschirm dimmt nach';

  @override
  String get nextWorld => 'Nächste Welt';

  @override
  String get liveActivity => 'Sperrbildschirm-Karte';

  @override
  String get liveActivityHint =>
      'Zeigt beim Laden den Akkustand auf dem Sperrbildschirm und in der Dynamic Island.';

  @override
  String get iosStep1 => 'Öffne die App Kurzbefehle und tippe auf Automation.';

  @override
  String get iosStep2 => 'Tippe auf + und wähle Ladegerät.';

  @override
  String get iosStep3 =>
      'Wähle Ist verbunden und Sofort ausführen. Schalte Bei Ausführung benachrichtigen aus.';

  @override
  String get iosStep4 =>
      'Tippe auf Weiter, suche Juiceling und wähle Charging World (⚡).';

  @override
  String get iosStep5 => 'Fertig. Stecke dein Handy zum Testen an.';

  @override
  String get setLiveWallpaper => 'Als Live-Hintergrund';

  @override
  String get rewardsTitle => 'Gesundes Laden';

  @override
  String get healthyUnplugsTitle => 'Bei 80–90 % abstecken';

  @override
  String get healthyUnplugsHint =>
      'Stecke dreimal hintereinander zwischen 80 % und 90 % ab, um eine neue Welt freizuschalten.';

  @override
  String progressOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get nightsTitle => 'Nächte ohne Ladegerät';

  @override
  String get nightsHint =>
      'Lass dein Handy nicht die ganze Nacht am Ladegerät. Alle 7 Nächte am Stück gibt es eine Welt.';

  @override
  String nightsCount(int n) {
    return '$n Nächte';
  }

  @override
  String bestStreak(int n) {
    return 'Bestwert: $n';
  }

  @override
  String get unlockedEarly => 'Früh freigeschaltet';

  @override
  String get noRewardsYet => 'Deine erste Belohnung ist unterwegs.';

  @override
  String get newWorldUnlocked => 'Neue Welt freigeschaltet!';

  @override
  String get newWorldBody => 'Dank deiner gesunden Lade-Serie.';

  @override
  String get alert80Toggle => 'Bei 80 % benachrichtigen';

  @override
  String get alert80Title => '80 % erreicht';

  @override
  String get alert80Body => 'Stecke jetzt ab, um deine Serie zu halten.';

  @override
  String get weeklyToggle => 'Wochenzusammenfassung';

  @override
  String get weeklyTitle => 'Deine Lade-Woche';

  @override
  String weeklyBody(int healthy, int nights) {
    return 'Diese Woche: $healthy× gesund abgesteckt und $nights Nächte ohne Ladegerät.';
  }

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get sessionsLabel => 'Ladungen';

  @override
  String get healthyLabel => 'Gesund';

  @override
  String get nightsLabel => 'Gute Nächte';

  @override
  String get openWorld => 'Öffnen';

  @override
  String get simulate => '3 gesunde Ladungen simulieren';

  @override
  String get ob1Title => 'Steck dein Ladegerät ein';

  @override
  String get ob1Sub => 'Laden füttert deine Welt. Sieh zu, wie sie sich füllt.';

  @override
  String get ob1Drag => 'Kein Ladegerät in der Nähe? Zum Füllen ziehen.';

  @override
  String get ob2Title => 'Neig dein Handy';

  @override
  String get ob2Sub => 'Jede Welt folgt deiner Hand.';

  @override
  String get ob3Title => 'Wähle deinen Stil';

  @override
  String get ob3Sub => 'Du kannst ihn jederzeit ändern.';

  @override
  String get ob4Title => 'Lädst du über Nacht?';

  @override
  String get ob4Sub =>
      'Stecke bei 80–90 % ab und lade nicht die ganze Nacht – so schaltest du gratis neue Welten frei.';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get ob5Title => 'Bleib auf dem Laufenden';

  @override
  String get ob5Sub =>
      'Ein Hinweis bei 80 % und eine wöchentliche Zusammenfassung. Kein Spam.';

  @override
  String get allowNotifications => 'Mitteilungen erlauben';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get continueBtn => 'Weiter';

  @override
  String get setupTitle => 'Mach es automatisch';

  @override
  String get setupSubIos =>
      'Richte einmal eine Kurzbefehle-Automation ein. Dann öffnet sich Juiceling bei jedem Einstecken.';

  @override
  String get setupSubAndroid =>
      'Gib Juiceling diese Berechtigungen, damit es sich beim Einstecken öffnet.';

  @override
  String get iosS1 => 'Öffne die App Kurzbefehle – nicht die Einstellungen.';

  @override
  String get iosS2 => 'Tippe unten auf Automation.';

  @override
  String get iosS3 => 'Tippe auf + und wähle Ladegerät.';

  @override
  String get iosS4 => 'Wähle Ist verbunden und Sofort ausführen.';

  @override
  String get iosS5 =>
      'Füge die Juiceling-Aktion Charging World ⚡ hinzu und tippe auf Fertig.';

  @override
  String get mockAutomation => 'Automation';

  @override
  String get mockCharger => 'Ladegerät';

  @override
  String get mockConnected => 'Ist verbunden';

  @override
  String get mockRunNow => 'Sofort ausführen';

  @override
  String get notificationsLabel => 'Mitteilungen';

  @override
  String get testIt => 'Testen';

  @override
  String get testTitle => 'Abstecken, dann einstecken';

  @override
  String get testSubIos =>
      'Geh zum Home-Bildschirm, stecke ab und wieder ein. Juiceling sollte sich von selbst öffnen.';

  @override
  String get testSubAndroid =>
      'Stecke ab und wieder ein. Juiceling sollte sich von selbst öffnen.';

  @override
  String get waiting => 'Warte auf das Ladegerät …';

  @override
  String get successTitle => 'Es funktioniert!';

  @override
  String get successSub => 'Juiceling begrüßt dich jetzt bei jedem Laden.';

  @override
  String get done => 'Fertig';

  @override
  String get didntOpen => 'Es hat sich nicht geöffnet';

  @override
  String get troubleTitle => 'Lass es uns beheben';

  @override
  String get troubleIos1 =>
      'Prüfe, dass du die Automation in der App Kurzbefehle bearbeitet hast, nicht in den Einstellungen.';

  @override
  String get troubleIos2 =>
      'Öffne die Automation: Sie darf nicht deaktiviert sein, und Sofort ausführen muss gewählt sein.';

  @override
  String get troubleIos3 =>
      'Die Aktion muss Juiceling → Charging World sein. Starte das Handy neu, falls es weiterhin nicht läuft.';

  @override
  String get troubleAndroid1 => 'Aktiviere Beim Anstecken öffnen.';

  @override
  String get troubleAndroid2 =>
      'Erlaube Über anderen Apps einblenden oder tippe auf die Mitteilung.';

  @override
  String get troubleAndroid3 =>
      'Wenn dein Handy Hintergrund-Apps beendet, schalte die Akku-Optimierung für Juiceling aus.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get skip => 'Überspringen';

  @override
  String get setupAgain => 'Einrichtung erneut starten';

  @override
  String get openShortcutsApp => 'Kurzbefehle öffnen';

  @override
  String get paywallTitle => 'Alle Welten freischalten';

  @override
  String get feat1 => '110 lebendige Welten, die aufs Laden reagieren';

  @override
  String get feat2 => 'Öffnet sich von selbst beim Einstecken';

  @override
  String get feat3 => 'Jede Woche neue Welten';

  @override
  String get planYearly => 'Jährlich';

  @override
  String get planMonthly => 'Monatlich';

  @override
  String get planLifetime => 'Lebenslang';

  @override
  String get mostPopular => 'Am beliebtesten';

  @override
  String freeTrialDays(int days) {
    return '$days Tage gratis';
  }

  @override
  String perMonth(String price) {
    return '$price/Monat';
  }

  @override
  String get oneTimePayment => 'Einmalzahlung';

  @override
  String get startTrial => 'Gratis testen';

  @override
  String legalTrial(int days, String price) {
    return '$days Tage gratis, danach $price pro Jahr. Verlängert sich automatisch, sofern nicht mindestens 24 Stunden vor Ablauf gekündigt. Verwalten oder kündigen in den Kontoeinstellungen.';
  }

  @override
  String legalYearly(String price) {
    return '$price pro Jahr. Verlängert sich automatisch, sofern nicht mindestens 24 Stunden vor Ablauf gekündigt. Verwalten oder kündigen in den Kontoeinstellungen.';
  }

  @override
  String legalMonthly(String price) {
    return '$price pro Monat. Verlängert sich automatisch, sofern nicht mindestens 24 Stunden vor Ablauf gekündigt. Verwalten oder kündigen in den Kontoeinstellungen.';
  }

  @override
  String legalLifetime(String price) {
    return 'Einmalzahlung von $price. Kein Abo.';
  }

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get termsOfUse => 'Nutzungsbedingungen (EULA)';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get restoreDone => 'Deine Käufe wurden wiederhergestellt.';

  @override
  String get restoreNone => 'Keine früheren Käufe gefunden.';

  @override
  String get storeUnavailable =>
      'Der Store ist gerade nicht verfügbar. Bitte versuche es später erneut.';

  @override
  String get purchaseFailed =>
      'Der Kauf hat nicht geklappt. Es wurde nichts abgebucht.';

  @override
  String get debugContinue => 'Weiter (Debug)';

  @override
  String get proBadge => 'PRO';

  @override
  String get language => 'Sprache';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get sectionGeneral => 'Allgemein';

  @override
  String get sectionPurchases => 'Käufe';

  @override
  String get sectionAbout => 'Über';

  @override
  String get manageSubscription => 'Abo verwalten';

  @override
  String get supportFeedback => 'Support & Feedback';

  @override
  String get developer => 'Entwickler';

  @override
  String get appVersion => 'Version';

  @override
  String get automationSetup => 'Automation & Sperrbildschirm';

  @override
  String get proActive => 'Juiceling Pro ist aktiv';

  @override
  String get getPro => 'Juiceling Pro holen';

  @override
  String get watchAdTry => 'Werbung ansehen, 24 Stunden testen';

  @override
  String get adNotReady =>
      'Gerade keine Werbung verfügbar. Versuche es gleich noch einmal.';

  @override
  String get notifChannel => 'Gesundes Laden';

  @override
  String get haveCode => 'Hast du einen Code?';

  @override
  String get enterCode => 'Code eingeben';

  @override
  String get redeemCode => 'Einlösen';

  @override
  String get codeInvalid => 'Dieser Code ist ungültig.';
}
