// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Juiceling';

  @override
  String get worldsTitle => 'Dünyalar';

  @override
  String worldsCount(int count) {
    return '$count dünya';
  }

  @override
  String get charge => 'Şarj';

  @override
  String unlocksOn(String date) {
    return '$date tarihinde açılır';
  }

  @override
  String get tiltHint => 'Telefonunu eğ ya da parmağınla sürükle';

  @override
  String get collection_calm => 'Sakin';

  @override
  String get collection_cosmos => 'Kozmos';

  @override
  String get collection_retro => 'Retro';

  @override
  String get collection_ocean => 'Okyanus';

  @override
  String get collection_forest => 'Orman';

  @override
  String get collection_neon => 'Neon';

  @override
  String get collection_sunset => 'Gün Batımı';

  @override
  String get collection_crystal => 'Kristal';

  @override
  String get collection_mech => 'Mekanik';

  @override
  String get collection_candy => 'Şeker';

  @override
  String get collection_mono => 'Mono';

  @override
  String get all => 'Tümü';

  @override
  String get charging => 'Şarj oluyor';

  @override
  String get notCharging => 'Şarj olmuyor';

  @override
  String get fullyCharged => 'Tam dolu';

  @override
  String fullIn(String time) {
    return '$time içinde dolacak';
  }

  @override
  String durHm(int h, int m) {
    return '$h sa $m dk';
  }

  @override
  String durM(int m) {
    return '$m dk';
  }

  @override
  String get useForCharging => 'Şarjda kullan';

  @override
  String get inUse => 'Kullanılıyor';

  @override
  String get settings => 'Ayarlar';

  @override
  String get autoOpen => 'Şarj takılınca aç';

  @override
  String get autoOpenHint => 'Bildirimli küçük bir arka plan servisi çalışır.';

  @override
  String get overlayPermission => 'Diğer uygulamaların üzerinde göster';

  @override
  String get overlayHint => 'İzin yoksa gösteriyi bir bildirim açar.';

  @override
  String get granted => 'İzin verildi';

  @override
  String get allow => 'İzin ver';

  @override
  String get iosAutomationTitle => 'Kestirmeler otomasyonu';

  @override
  String get openShortcuts => 'Kestirmeler\'i aç';

  @override
  String get nightDim => 'Ekran kararma süresi';

  @override
  String get nextWorld => 'Sonraki dünya';

  @override
  String get liveActivity => 'Kilit ekranı kartı';

  @override
  String get liveActivityHint =>
      'Şarj sırasında kilit ekranında ve Dynamic Island\'da şarj seviyesini gösterir.';

  @override
  String get iosStep1 =>
      'Kestirmeler uygulamasını açın ve Otomasyon\'a dokunun.';

  @override
  String get iosStep2 => '+ simgesine dokunun ve Şarj Aleti\'ni seçin.';

  @override
  String get iosStep3 =>
      'Bağlandığında ve Hemen Çalıştır\'ı seçin. Çalıştırıldığında Bildir\'i kapatın.';

  @override
  String get iosStep4 =>
      'İleri\'ye dokunun, Juiceling\'i arayın ve Charging World (⚡) eylemini seçin.';

  @override
  String get iosStep5 => 'Bitti. Denemek için telefonunuzu şarja takın.';

  @override
  String get setLiveWallpaper => 'Canlı duvar kâğıdı yap';

  @override
  String get rewardsTitle => 'Sağlıklı şarj';

  @override
  String get healthyUnplugsTitle => '%80–90\'da çıkar';

  @override
  String get healthyUnplugsHint =>
      'Art arda üç kez %80 ile %90 arasında fişten çekerek yeni bir dünyanın kilidini aç.';

  @override
  String progressOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get nightsTitle => 'Prizsiz geceler';

  @override
  String get nightsHint =>
      'Telefonunu bütün gece prizde bırakma. Art arda her 7 gece bir dünya açar.';

  @override
  String nightsCount(int n) {
    return '$n gece';
  }

  @override
  String bestStreak(int n) {
    return 'En iyi: $n';
  }

  @override
  String get unlockedEarly => 'Erken açılanlar';

  @override
  String get noRewardsYet => 'İlk ödülün yolda.';

  @override
  String get newWorldUnlocked => 'Yeni dünya açıldı!';

  @override
  String get newWorldBody => 'Sağlıklı şarj serin sayesinde.';

  @override
  String get alert80Toggle => '%80\'de bildir';

  @override
  String get alert80Title => '%80\'e ulaştın';

  @override
  String get alert80Body => 'Serini sürdürmek için şimdi fişten çek.';

  @override
  String get weeklyToggle => 'Haftalık özet';

  @override
  String get weeklyTitle => 'Şarj haftan';

  @override
  String weeklyBody(int healthy, int nights) {
    return 'Bu hafta: $healthy sağlıklı fişten çekme ve $nights prizsiz gece.';
  }

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String get sessionsLabel => 'Şarj';

  @override
  String get healthyLabel => 'Sağlıklı';

  @override
  String get nightsLabel => 'İyi geceler';

  @override
  String get openWorld => 'Aç';

  @override
  String get simulate => '3 sağlıklı şarjı simüle et';

  @override
  String get ob1Title => 'Şarj kablonu tak';

  @override
  String get ob1Sub => 'Şarj dünyanı besler. Dolmasını izle.';

  @override
  String get ob1Drag => 'Şarj aleti yakında değil mi? Doldurmak için sürükle.';

  @override
  String get ob2Title => 'Telefonunu eğ';

  @override
  String get ob2Sub => 'Her dünya elini takip eder.';

  @override
  String get ob3Title => 'Tarzını seç';

  @override
  String get ob3Sub => 'İstediğin zaman değiştirebilirsin.';

  @override
  String get ob4Title => 'Telefonunu gece şarjda bırakır mısın?';

  @override
  String get ob4Sub =>
      '%80–90\'da fişten çek, bütün gece prizde bırakma; yeni dünyalar ücretsiz açılsın.';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get ob5Title => 'Haberdar ol';

  @override
  String get ob5Sub =>
      '%80\'de küçük bir hatırlatma ve haftalık şarj özeti. Spam yok.';

  @override
  String get allowNotifications => 'Bildirimlere izin ver';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get continueBtn => 'Devam';

  @override
  String get setupTitle => 'Otomatik hale getir';

  @override
  String get setupSubIos =>
      'Bir kez Kestirmeler otomasyonu kur. Juiceling her şarja takışında kendiliğinden açılsın.';

  @override
  String get setupSubAndroid =>
      'Şarja takınca açılabilmesi için Juiceling\'e bu izinleri ver.';

  @override
  String get iosS1 => 'Kestirmeler uygulamasını aç — Ayarlar\'ı değil.';

  @override
  String get iosS2 => 'Alttaki Otomasyon\'a dokun.';

  @override
  String get iosS3 => '+ simgesine dokun, Şarj Aleti\'ni seç.';

  @override
  String get iosS4 => 'Bağlandığında ve Hemen Çalıştır\'ı seç.';

  @override
  String get iosS5 =>
      'Juiceling\'in Charging World ⚡ eylemini ekle ve Bitti\'ye dokun.';

  @override
  String get mockAutomation => 'Otomasyon';

  @override
  String get mockCharger => 'Şarj Aleti';

  @override
  String get mockConnected => 'Bağlandığında';

  @override
  String get mockRunNow => 'Hemen Çalıştır';

  @override
  String get notificationsLabel => 'Bildirimler';

  @override
  String get testIt => 'Dene';

  @override
  String get testTitle => 'Fişi çek, sonra tak';

  @override
  String get testSubIos =>
      'Ana ekrana dön, fişi çek ve tekrar tak. Juiceling kendiliğinden açılmalı.';

  @override
  String get testSubAndroid =>
      'Fişi çek ve tekrar tak. Juiceling kendiliğinden açılmalı.';

  @override
  String get waiting => 'Şarj bekleniyor…';

  @override
  String get successTitle => 'Çalışıyor!';

  @override
  String get successSub => 'Juiceling artık her şarjda seni karşılayacak.';

  @override
  String get done => 'Bitti';

  @override
  String get didntOpen => 'Açılmadı';

  @override
  String get troubleTitle => 'Birlikte düzeltelim';

  @override
  String get troubleIos1 =>
      'Otomasyonu Ayarlar\'da değil, Kestirmeler uygulamasında kurduğundan emin ol.';

  @override
  String get troubleIos2 =>
      'Otomasyonun altında Etkin Değil yazmamalı ve Hemen Çalıştır seçili olmalı.';

  @override
  String get troubleIos3 =>
      'Eylem Juiceling → Charging World olmalı. Hâlâ çalışmazsa telefonu yeniden başlat.';

  @override
  String get troubleAndroid1 => 'Şarj takılınca aç\'ı etkinleştir.';

  @override
  String get troubleAndroid2 =>
      'Diğer uygulamaların üzerinde göster iznini ver ya da çıkan bildirime dokun.';

  @override
  String get troubleAndroid3 =>
      'Telefonun arka plandaki uygulamaları kapatıyorsa Juiceling için pil optimizasyonunu kapat.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get skip => 'Atla';

  @override
  String get setupAgain => 'Kurulum sihirbazını tekrar aç';

  @override
  String get openShortcutsApp => 'Kestirmeler\'i aç';

  @override
  String get paywallTitle => 'Tüm dünyaların kilidini aç';

  @override
  String get feat1 => 'Şarja tepki veren 110 canlı dünya';

  @override
  String get feat2 => 'Şarja takınca kendiliğinden açılır';

  @override
  String get feat3 => 'Her hafta yeni dünyalar';

  @override
  String get planYearly => 'Yıllık';

  @override
  String get planMonthly => 'Aylık';

  @override
  String get planLifetime => 'Ömür boyu';

  @override
  String get mostPopular => 'En popüler';

  @override
  String freeTrialDays(int days) {
    return '$days gün ücretsiz';
  }

  @override
  String perMonth(String price) {
    return '$price/ay';
  }

  @override
  String get oneTimePayment => 'Tek seferlik ödeme';

  @override
  String get startTrial => 'Ücretsiz denemeyi başlat';

  @override
  String legalTrial(int days, String price) {
    return '$days gün ücretsiz, ardından yıllık $price. Dönem bitiminden en az 24 saat önce iptal edilmezse otomatik yenilenir. Hesap ayarlarından yönetebilir veya iptal edebilirsin.';
  }

  @override
  String legalYearly(String price) {
    return 'Yıllık $price. Dönem bitiminden en az 24 saat önce iptal edilmezse otomatik yenilenir. Hesap ayarlarından yönetebilir veya iptal edebilirsin.';
  }

  @override
  String legalMonthly(String price) {
    return 'Aylık $price. Dönem bitiminden en az 24 saat önce iptal edilmezse otomatik yenilenir. Hesap ayarlarından yönetebilir veya iptal edebilirsin.';
  }

  @override
  String legalLifetime(String price) {
    return 'Tek seferlik $price. Abonelik yok.';
  }

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get termsOfUse => 'Kullanım Koşulları (EULA)';

  @override
  String get restorePurchases => 'Satın Almaları Geri Yükle';

  @override
  String get restoreDone => 'Satın almaların geri yüklendi.';

  @override
  String get restoreNone => 'Önceki satın alma bulunamadı.';

  @override
  String get storeUnavailable =>
      'Mağaza şu anda kullanılamıyor. Lütfen daha sonra tekrar dene.';

  @override
  String get purchaseFailed => 'Satın alma tamamlanmadı. Ücret alınmadı.';

  @override
  String get debugContinue => 'Devam (debug)';

  @override
  String get proBadge => 'PRO';

  @override
  String get language => 'Dil';

  @override
  String get systemDefault => 'Sistem varsayılanı';

  @override
  String get sectionGeneral => 'Genel';

  @override
  String get sectionPurchases => 'Satın alımlar';

  @override
  String get sectionAbout => 'Hakkında';

  @override
  String get manageSubscription => 'Aboneliği yönet';

  @override
  String get supportFeedback => 'Destek ve geri bildirim';

  @override
  String get developer => 'Geliştirici';

  @override
  String get appVersion => 'Sürüm';

  @override
  String get automationSetup => 'Otomasyon ve kilit ekranı';

  @override
  String get proActive => 'Juiceling Pro etkin';

  @override
  String get getPro => 'Juiceling Pro\'ya geç';

  @override
  String get watchAdTry => 'Reklam izle, 24 saat dene';

  @override
  String get adNotReady => 'Şu an reklam yok. Birazdan tekrar dene.';

  @override
  String get notifChannel => 'Sağlıklı şarj';

  @override
  String get haveCode => 'Kodun var mı?';

  @override
  String get enterCode => 'Kodunu gir';

  @override
  String get redeemCode => 'Kullan';

  @override
  String get codeInvalid => 'Bu kod geçerli değil.';
}
