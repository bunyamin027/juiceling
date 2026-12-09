// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Juiceling';

  @override
  String get worldsTitle => 'Mondes';

  @override
  String worldsCount(int count) {
    return '$count mondes';
  }

  @override
  String get charge => 'Charge';

  @override
  String unlocksOn(String date) {
    return 'Disponible le $date';
  }

  @override
  String get tiltHint => 'Inclinez le téléphone ou faites glisser';

  @override
  String get collection_calm => 'Calme';

  @override
  String get collection_cosmos => 'Cosmos';

  @override
  String get collection_retro => 'Rétro';

  @override
  String get collection_ocean => 'Océan';

  @override
  String get collection_forest => 'Forêt';

  @override
  String get collection_neon => 'Néon';

  @override
  String get collection_sunset => 'Crépuscule';

  @override
  String get collection_crystal => 'Cristal';

  @override
  String get collection_mech => 'Mécanique';

  @override
  String get collection_candy => 'Bonbon';

  @override
  String get collection_mono => 'Mono';

  @override
  String get all => 'Tous';

  @override
  String get charging => 'En charge';

  @override
  String get notCharging => 'Pas en charge';

  @override
  String get fullyCharged => 'Charge complète';

  @override
  String fullIn(String time) {
    return 'Plein dans $time';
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
  String get useForCharging => 'Utiliser en charge';

  @override
  String get inUse => 'Utilisé';

  @override
  String get settings => 'Réglages';

  @override
  String get autoOpen => 'Ouvrir au branchement';

  @override
  String get autoOpenHint =>
      'Un petit service en arrière-plan avec une notification.';

  @override
  String get overlayPermission => 'Afficher par-dessus les autres apps';

  @override
  String get overlayHint => 'Sans cela, une notification ouvre le spectacle.';

  @override
  String get granted => 'Autorisé';

  @override
  String get allow => 'Autoriser';

  @override
  String get iosAutomationTitle => 'Automatisation Raccourcis';

  @override
  String get openShortcuts => 'Ouvrir Raccourcis';

  @override
  String get nightDim => 'L\'écran s\'assombrit après';

  @override
  String get nextWorld => 'Monde suivant';

  @override
  String get liveActivity => 'Carte écran verrouillé';

  @override
  String get liveActivityHint =>
      'Affiche la charge sur l\'écran verrouillé et dans la Dynamic Island pendant la recharge.';

  @override
  String get iosStep1 => 'Ouvre l\'app Raccourcis et touche Automatisation.';

  @override
  String get iosStep2 => 'Touche + et choisis Chargeur.';

  @override
  String get iosStep3 =>
      'Choisis Est branché et Exécuter immédiatement. Désactive M\'avertir lors de l\'exécution.';

  @override
  String get iosStep4 =>
      'Touche Suivant, cherche Juiceling et choisis Charging World (⚡).';

  @override
  String get iosStep5 => 'Terminé. Branche ton téléphone pour tester.';

  @override
  String get setLiveWallpaper => 'Définir en fond animé';

  @override
  String get rewardsTitle => 'Charge saine';

  @override
  String get healthyUnplugsTitle => 'Débranche à 80–90 %';

  @override
  String get healthyUnplugsHint =>
      'Débranche trois fois de suite entre 80 % et 90 % pour débloquer un nouveau monde.';

  @override
  String progressOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get nightsTitle => 'Nuits sans chargeur';

  @override
  String get nightsHint =>
      'Ne laisse pas ton téléphone branché toute la nuit. Chaque série de 7 nuits débloque un monde.';

  @override
  String nightsCount(int n) {
    return '$n nuits';
  }

  @override
  String bestStreak(int n) {
    return 'Record : $n';
  }

  @override
  String get unlockedEarly => 'Débloqués en avance';

  @override
  String get noRewardsYet => 'Ta première récompense arrive.';

  @override
  String get newWorldUnlocked => 'Nouveau monde débloqué !';

  @override
  String get newWorldBody => 'Grâce à ta série de charges saines.';

  @override
  String get alert80Toggle => 'M\'avertir à 80 %';

  @override
  String get alert80Title => '80 % atteints';

  @override
  String get alert80Body => 'Débranche maintenant pour garder ta série.';

  @override
  String get weeklyToggle => 'Résumé hebdomadaire';

  @override
  String get weeklyTitle => 'Ta semaine de charge';

  @override
  String weeklyBody(int healthy, int nights) {
    return 'Cette semaine : $healthy débranchements sains et $nights nuits sans chargeur.';
  }

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get sessionsLabel => 'Charges';

  @override
  String get healthyLabel => 'Saines';

  @override
  String get nightsLabel => 'Bonnes nuits';

  @override
  String get openWorld => 'Ouvrir';

  @override
  String get simulate => 'Simuler 3 charges saines';

  @override
  String get ob1Title => 'Branche ton chargeur';

  @override
  String get ob1Sub => 'La charge nourrit ton monde. Regarde-le se remplir.';

  @override
  String get ob1Drag => 'Pas de chargeur ? Fais glisser pour remplir.';

  @override
  String get ob2Title => 'Incline ton téléphone';

  @override
  String get ob2Sub => 'Chaque monde suit ta main.';

  @override
  String get ob3Title => 'Choisis ton style';

  @override
  String get ob3Sub => 'Tu peux le changer à tout moment.';

  @override
  String get ob4Title => 'Tu charges la nuit ?';

  @override
  String get ob4Sub =>
      'Débranche à 80–90 % et évite les nuits branchées pour débloquer gratuitement de nouveaux mondes.';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ob5Title => 'Reste informé';

  @override
  String get ob5Sub =>
      'Un rappel à 80 % et un résumé hebdomadaire. Pas de spam.';

  @override
  String get allowNotifications => 'Autoriser les notifications';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get continueBtn => 'Continuer';

  @override
  String get setupTitle => 'Rends-le automatique';

  @override
  String get setupSubIos =>
      'Crée une automatisation Raccourcis une fois. Juiceling s\'ouvrira à chaque branchement.';

  @override
  String get setupSubAndroid =>
      'Donne ces autorisations à Juiceling pour qu\'il s\'ouvre au branchement.';

  @override
  String get iosS1 => 'Ouvre l\'app Raccourcis – pas les Réglages.';

  @override
  String get iosS2 => 'Touche Automatisation en bas.';

  @override
  String get iosS3 => 'Touche + et choisis Chargeur.';

  @override
  String get iosS4 => 'Choisis Est branché et Exécuter immédiatement.';

  @override
  String get iosS5 =>
      'Ajoute l\'action Juiceling Charging World ⚡ puis touche OK.';

  @override
  String get mockAutomation => 'Automatisation';

  @override
  String get mockCharger => 'Chargeur';

  @override
  String get mockConnected => 'Est branché';

  @override
  String get mockRunNow => 'Exécuter immédiatement';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get testIt => 'Tester';

  @override
  String get testTitle => 'Débranche, puis rebranche';

  @override
  String get testSubIos =>
      'Va sur l\'écran d\'accueil, débranche puis rebranche. Juiceling devrait s\'ouvrir tout seul.';

  @override
  String get testSubAndroid =>
      'Débranche puis rebranche. Juiceling devrait s\'ouvrir tout seul.';

  @override
  String get waiting => 'En attente du chargeur…';

  @override
  String get successTitle => 'Ça marche !';

  @override
  String get successSub =>
      'Juiceling t\'accueillera désormais à chaque charge.';

  @override
  String get done => 'Terminé';

  @override
  String get didntOpen => 'Ça ne s\'est pas ouvert';

  @override
  String get troubleTitle => 'Réglons ça';

  @override
  String get troubleIos1 =>
      'Vérifie que tu as modifié l\'automatisation dans l\'app Raccourcis, pas dans les Réglages.';

  @override
  String get troubleIos2 =>
      'Ouvre l\'automatisation : elle ne doit pas être désactivée et Exécuter immédiatement doit être choisi.';

  @override
  String get troubleIos3 =>
      'L\'action doit être Juiceling → Charging World. Redémarre le téléphone si rien ne se passe.';

  @override
  String get troubleAndroid1 => 'Active Ouvrir au branchement.';

  @override
  String get troubleAndroid2 =>
      'Autorise l\'affichage par-dessus les autres apps ou touche la notification.';

  @override
  String get troubleAndroid3 =>
      'Si ton téléphone ferme les apps en arrière-plan, désactive l\'optimisation de batterie pour Juiceling.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get skip => 'Passer';

  @override
  String get setupAgain => 'Relancer l\'assistant';

  @override
  String get openShortcutsApp => 'Ouvrir Raccourcis';

  @override
  String get paywallTitle => 'Débloque tous les mondes';

  @override
  String get feat1 => '110 mondes vivants qui réagissent à la charge';

  @override
  String get feat2 => 'S\'ouvre tout seul au branchement';

  @override
  String get feat3 => 'De nouveaux mondes chaque semaine';

  @override
  String get planYearly => 'Annuel';

  @override
  String get planMonthly => 'Mensuel';

  @override
  String get planLifetime => 'À vie';

  @override
  String get mostPopular => 'Le plus populaire';

  @override
  String freeTrialDays(int days) {
    return '$days jours gratuits';
  }

  @override
  String perMonth(String price) {
    return '$price/mois';
  }

  @override
  String get oneTimePayment => 'Paiement unique';

  @override
  String get startTrial => 'Commencer l\'essai gratuit';

  @override
  String legalTrial(int days, String price) {
    return '$days jours gratuits, puis $price par an. Renouvellement automatique sauf résiliation au moins 24 h avant la fin de la période. Gère ou annule dans les réglages de ton compte.';
  }

  @override
  String legalYearly(String price) {
    return '$price par an. Renouvellement automatique sauf résiliation au moins 24 h avant la fin de la période. Gère ou annule dans les réglages de ton compte.';
  }

  @override
  String legalMonthly(String price) {
    return '$price par mois. Renouvellement automatique sauf résiliation au moins 24 h avant la fin de la période. Gère ou annule dans les réglages de ton compte.';
  }

  @override
  String legalLifetime(String price) {
    return 'Paiement unique de $price. Sans abonnement.';
  }

  @override
  String get privacyPolicy => 'Confidentialité';

  @override
  String get termsOfUse => 'Conditions d\'utilisation (CLUF)';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get restoreDone => 'Tes achats ont été restaurés.';

  @override
  String get restoreNone => 'Aucun achat précédent trouvé.';

  @override
  String get storeUnavailable =>
      'La boutique n\'est pas disponible pour le moment. Réessaie plus tard.';

  @override
  String get purchaseFailed =>
      'L\'achat n\'a pas abouti. Tu n\'as pas été débité.';

  @override
  String get debugContinue => 'Continuer (debug)';

  @override
  String get proBadge => 'PRO';

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String get sectionGeneral => 'Général';

  @override
  String get sectionPurchases => 'Achats';

  @override
  String get sectionAbout => 'À propos';

  @override
  String get manageSubscription => 'Gérer l\'abonnement';

  @override
  String get supportFeedback => 'Assistance et avis';

  @override
  String get developer => 'Développeur';

  @override
  String get appVersion => 'Version';

  @override
  String get automationSetup => 'Automatisation et écran verrouillé';

  @override
  String get proActive => 'Juiceling Pro est actif';

  @override
  String get getPro => 'Passer à Juiceling Pro';

  @override
  String get watchAdTry => 'Regarder une pub, l\'essayer 24 heures';

  @override
  String get adNotReady =>
      'Aucune pub disponible pour le moment. Réessaie dans un instant.';

  @override
  String get notifChannel => 'Recharge saine';

  @override
  String get haveCode => 'Vous avez un code ?';

  @override
  String get enterCode => 'Saisissez votre code';

  @override
  String get redeemCode => 'Utiliser';

  @override
  String get codeInvalid => 'Ce code n\'est pas valide.';
}
