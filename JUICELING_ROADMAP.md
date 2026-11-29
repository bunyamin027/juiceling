# Juiceling — Uygulama Yol Haritası (AI ajan talimatı)

> Bu dosya bir AI kod ajanına (Claude Code vb.) verilir. Ajan fazları **sırayla** uygular, her fazın sonunda **Kabul** maddelerini kontrol eder, sonra devam eder.
> **Token kuralı:** Gereksiz açıklama yazma, dosyaları baştan tekrar okuma, büyük dosyaları tek seferde üret, sadece değişen kısmı düzenle. Soru sorma; belirsizlikte en makul varsayımı seç ve `DECISIONS.md`'ye tek satır yaz.

## 0. Sabitler

| Anahtar | Değer |
|---|---|
| Uygulama adı | Juiceling |
| Bundle / package id | `com.kahramanapp.juiceling` |
| Geliştirici | Kahramanapp |
| Platform | iOS + Android, **Flutter** (stable, güncel sürüm) |
| Min. sürüm | iOS 17, Android API 26 |
| Diller | en (varsayılan), de, fr, tr, ar (**RTL**) |
| Gizlilik | https://www.kahramanapp.com/privacy |
| EULA | https://www.apple.com/legal/internet-services/itunes/dev/stdeula/ |
| Destek | kahramandev01@gmail.com |
| Ödeme | RevenueCat (`purchases_flutter`), entitlement: `pro` |
| Ürünler | `juiceling_monthly` 4,99 $ · `juiceling_yearly` 49,99 $ (3 gün deneme) · `juiceling_lifetime` 99,99 $ (non-consumable) |
| Analitik | Firebase Analytics (Google Analytics) |
| Reklam | Google AdMob + UMP (GDPR onayı) |
| İkon | `assets/icon_b_mascot.svg` (kesin) |

**Konsept:** Telefon şarja takılınca açılan, şarj yüzdesine ve telefonun eğimine tepki veren 110 canlı "dünya". Tüm görseller kodda üretilir (shader + CustomPainter). Harici görsel/video/ses asset'i ve sunucu yok.

## 1. Proje kurulumu

- `flutter create --org com.kahramanapp --project-name juiceling --platforms ios,android .`
- Paketler: `purchases_flutter`, `firebase_core`, `firebase_analytics`, `firebase_remote_config`, `google_mobile_ads`, `app_tracking_transparency`, `battery_plus`, `sensors_plus`, `shared_preferences`, `flutter_localizations`, `intl`, `url_launcher`, `home_widget`, `live_activities`, `flutter_local_notifications`, `in_app_review`, `flutter_launcher_icons`, `flutter_native_splash`.
- Klasörler: `lib/core` (tema, servisler), `lib/worlds` (motorlar + presetler), `lib/features/{onboarding,paywall,home,charging,settings,rewards}`, `shaders/`, `l10n/`.
- Durum yönetimi: basit (`ChangeNotifier` + `provider` ya da `riverpod`); fazla soyutlama yok.
- **Kabul:** Her iki platformda boş uygulama derleniyor ve açılıyor.

## 2. Dünya motoru (110 dünya, sıfır maliyet)

- 12 motor, her biri `World` arayüzü: `paint(canvas, size, t, charge 0..1, tilt Offset)`.
- Render: Flutter `FragmentProgram` GLSL shader'ları (`shaders/*.frag`, pubspec `shaders:` altında) ve `CustomPainter`. "3D" görünüm SDF raymarching shader'larıyla elde edilir.
- Motorlar: Sıvı dolum · Büyüme (L-sistem) · Parçacık akışı · Işık/şehir · Gökyüzü (aurora, nebula) · Yörünge/mekanik · Minimal geometri (metaball, cam küre) · Voxel inşa · Fizik objeleri · Paralaks manzara · Retro/piksel · Dalga/frekans.
- Preset = JSON benzeri Dart sabiti: `{id, engine, palette[], shapeSet, motion, chargeRule, collection}`. Toplam 110 preset; 10–12 koleksiyon.
- **Kalite kuralı:** Aynı motordaki iki preset şekil, palet, hareket ve şarj tepkisinden en az 3'ünde farklı olmalı.
- Performans: 30 fps sınırı. Cihaz ısınırsa veya Düşük Güç Modu açıksa kalite düşer. Kullanıcının seçtiği süre sonunda ekranı karartan gece modu (varsayılan 3 dk).
- Yayın: 90 dünya açık, 20 dünya tarihe bağlı olarak haftada 2–3 tane açılır (`unlockDate`).
- **Kabul:** Galeri ekranında 110 dünya kaydırılabiliyor. Orta seviye bir telefonda her dünya 30 fps'te çalışıyor. Şarj yüzdesi kaydırıcısı ve eğim her dünyayı görünür şekilde değiştiriyor.

## 3. Şarj algılama ve otomasyon

- `battery_plus` ile seviye ve şarj durumu okunur; tam ekran şarj sahnesinde yüzde, saat ve tahmini dolma süresi gösterilir.
- **iOS:** Runner içine Swift ile App Intents eklenir: `ShowChargingWorld`, `ChangeWorld`, `LowPowerRecipe`. Bunlar Kestirmeler'de görünür. Kullanıcı "Şarj Cihazı → Bağlı → Uygulamayı Aç" otomasyonunu kurar.
- **iOS Live Activity** (`live_activities` + Widget Extension): Şarj sırasında kilit ekranında ve Dynamic Island'da yüzde ve mini dünya gösterilir.
- **Android:** Kullanıcı açarsa çalışan bir foreground service `ACTION_POWER_CONNECTED` olayını dinler; "diğer uygulamaların üzerinde göster" izni verildiyse şarj sahnesini açar, verilmediyse bildirim gösterir. Full-screen intent kullanılmaz (Play politikası).
- **Android canlı duvar kağıdı:** Native Kotlin `WallpaperService` seçili dünyayı çizer. iOS'ta karşılığı v1.1'de (Live Photo dışa aktarımı).
- Widget'lar (`home_widget`): pil seviyesi, iOS StandBy ve Android ana ekran.
- **Kabul:** Gerçek cihazda fiş takılınca iOS'ta otomasyonla, Android'de servisle sahne açılıyor; Live Activity kilit ekranında görünüyor.

## 4. Sağlıklı şarj ödülleri

- Şarj oturumları cihazda kaydedilir (başlangıç %, bitiş %, süre).
- Kurallar: %80–90'da fişten çekme serisi (3 kez) → yeni obje açılır. Gece boyunca prizde bırakılmayan gece serisi sürdürür. Haftalık özet bildirimi gönderilir.
- %80'e gelince isteğe bağlı bildirim.
- **Kabul:** Simüle edilmiş oturumlarla ödül açılıyor; bildirimler TR ve EN dilinde doğru.

## 5. Onboarding (paywall'a kadar 60 sn altında)

1. Tam ekran canlı akvaryum + "Şarj kablonu tak". Takılıysa su anında yükselir; değilse parmakla sürüklenen kaydırıcı gösterilir.
2. "Telefonunu eğ": sahne jiroskopla hareket eder.
3. Tarz seçimi (Sakin / Kozmos / Retro), canlı kartlarla.
4. "Telefonunu gece şarjda bırakır mısın?" → ödüller tek cümleyle anlatılır.
5. Bildirim izni, faydası anlatılarak istenir.
6. Paywall.
7. Satın alma sonrası kurulum sihirbazı: adım adım animasyonlu talimat (iOS'ta Kestirmeler, Android'de izinler).
8. Kurulum testi: "Fişi çek ve tak" → başarı ekranı ya da 3 maddelik sorun giderme.
9. İlk başarılı şarj animasyonundan sonra `in_app_review` ile puan istenir.

- iOS'ta ATT izni, reklam açıksa ve paywall'dan **sonra** sorulur. AB'de UMP onay formu ondan önce gösterilir.
- **Kabul:** 5 dilde, RTL dahil, taşma veya kesilme yok.

## 6. Paywall (hard, animasyonlu)

- Arka planda kullanıcının seçtiği dünya canlı olarak oynar. Plan kartları cam paneller; seçili kartın içindeki pil dolar. Üstte kilitli 6 dünyanın önizlemesi kayar. CTA düğmesi nabız atar.
- Varsayılan seçili plan: yıllık ("En popüler" rozeti, 3 gün deneme).
- Fiyatlar RevenueCat'in yerelleştirilmiş metinlerinden gelir; elle "$" yazılmaz.
- **Zorunlu öğeler:** deneme sonrası alınacak ücret ve yenilenme dönemi metni · Gizlilik Politikası linki · Kullanım Koşulları (EULA) linki · **Satın Almaları Geri Yükle** düğmesi.
- Kapatma düğmesi yok (hard paywall). Remote Config ile `paywall_closable` (varsayılan `false`) eklenir; `true` olursa 3 dünyalık ücretsiz mod ve ödüllü reklam açılır.
- **Kabul:** Sandbox / test hesabıyla 3 ürün satın alınıyor, geri yükleme çalışıyor, `pro` entitlement tüm kilitleri açıyor.

## 7. Ayarlar ekranı

Dil seçimi · Gece modu süresi · Bildirimler · Kurulum sihirbazını tekrar aç · Satın Almaları Geri Yükle · Aboneliği yönet (mağaza linki) · **Gizlilik Politikası** · **Kullanım Koşulları (EULA)** · **Destek ve Geri Bildirim** (`mailto:kahramandev01@gmail.com`, konu satırına uygulama sürümü eklenir) · **Geliştirici: Kahramanapp** · Uygulama sürümü.

## 8. Analitik ve reklam

- Firebase: `GoogleService-Info.plist` ve `google-services.json` dosyaları kullanıcı tarafından eklenir. Ajan yer tutucuyu ve `firebase_options.dart`'ı hazırlar.
- Olaylar: `onboarding_step`, `paywall_view`, `trial_start`, `purchase`, `restore`, `world_select`, `setup_test_result`, `charge_session`, `reward_unlock`.
- AdMob: Yalnızca `paywall_closable=true` olduğunda ve kullanıcı `pro` değilse ödüllü reklam gösterilir. Geçiş (interstitial) reklamı yok. Test ID'leri ile geliştirilir; gerçek ID'ler Remote Config'ten okunur.
- iOS `Info.plist`: `GADApplicationIdentifier`, `SKAdNetworkItems`, `NSUserTrackingUsageDescription` (5 dilde).
- `https://www.kahramanapp.com/app-ads.txt` dosyası yayınlanmalı (kullanıcı görevi).
- **Kabul:** DebugView'da olaylar görünüyor; test reklamı yalnızca bayrak açıkken çıkıyor.

## 9. Lokalizasyon

- `l10n/app_{en,de,fr,tr,ar}.arb`. Tüm metinler ARB'de; kodda sabit metin yok.
- Arapça için `Directionality` testi yapılır; ikonlar ve ilerleme yönü RTL'de aynalanır.
- Mağaza metinleri `store/<platform>/<dil>/` altında `.txt` dosyaları olarak üretilir (bkz. 11).

## 10. İkon ve açılış ekranı

- Seçilen SVG 1024×1024 PNG'ye çevrilir (alfa kanalı yok, köşe yuvarlama yok; iOS kendisi yuvarlar).
- `flutter_launcher_icons`: iOS ikonu + Android adaptive icon (ön plan: karakter/damla, arka plan: düz renk) + Play Store için 512×512 ikon.
- `flutter_native_splash`: ikon rengi zemin üzerinde logo.

## 11. Mağaza metinleri (5 dil × 2 mağaza)

Karakter sınırlarına uyulur ve doğrudan çeviri yapılmaz; her dilin kendi arama terimleri kullanılır.

| Alan | App Store | Google Play |
|---|---|---|
| Ad | 30 | 30 |
| Alt başlık / Kısa açıklama | 30 | 80 |
| Anahtar kelimeler | 100 (virgülle, boşluksuz, ad/alt başlıktaki kelimeler tekrarlanmaz) | — |
| Tanıtım metni | 170 | — |
| Açıklama | 4000 | 4000 |
| Yenilikler | 4000 | 500 |

EN temel metin:
- Ad: `Juiceling: Charging Animation`
- Alt başlık: `Live Wallpaper, Battery Widget`
- Anahtar kelimeler: `play,show,charger,effects,lock,screen,standby,3d,themes,aesthetic,health,life,alert,motion,glow,cool`
- Açıklama yapısı: tek cümle vaat → 5 madde fayda → nasıl çalışır (3 adım) → abonelik metni (fiyatlar, yenilenme, iptal) → Gizlilik ve EULA linkleri.
- "battery saver", "boost" veya "pil tasarrufu sağlar" gibi ölçemediğimiz iddialar kullanılmaz.

## 12. Ekran görüntüleri ve tanıtım görselleri (kodla üretilir)

- Uygulamaya yalnızca debug'da çalışan `ScreenshotMode` eklenir: her kare başlık metni + cihaz içi görüntü olarak tam piksel boyutunda çizilir. `integration_test` ile 5 dil için otomatik yakalanır.
- Kare sırası: (1) Tek canlı dünya "Your phone is a world. Charging feeds it." (2) Kilit ekranı + Live Activity (3) "110 living worlds" kolajı (4) Canlı duvar kağıdı (5) Widget / StandBy (6) Sağlıklı şarj ödülleri.
- Boyutlar: iOS 6.9" **1320×2868** (zorunlu), 6.5" 1284×2778 · Android telefon 1080×1920 (en az 2, en fazla 8) · Play **feature graphic 1024×500** · Play ikon 512×512.
- iPad desteği kapalı (`TARGETED_DEVICE_FAMILY = 1`); böylece iPad ekran görüntüsü gerekmez.
- Tanıtım videosu (isteğe bağlı): 15–30 sn, uygulamanın ekran kaydı.

## 13. App Store Connect (kullanıcı + ajan)

Kullanıcı görevleri tek tek listede; ajan bu listeyi `STORE_CHECKLIST.md` olarak üretir:
- [ ] App ID ve bundle id oluştur; App Groups (widget için) ve Push etkinleştir
- [ ] Uygulama kaydı oluştur (ad: Juiceling), birincil dil İngilizce, kategori Utilities (ikincil: Lifestyle)
- [ ] Abonelik grubu "Juiceling Pro": aylık ve yıllık (3 gün tanıtım teklifi), ayrıca ömür boyu non-consumable; fiyatlar ABD tabanlı
- [ ] RevenueCat: App Store bağlantısı (In-App Purchase Key) + ürünler + `pro` entitlement + `default` offering
- [ ] App Privacy etiketleri: Analytics ve reklam nedeniyle **"Usage Data" ve "Identifiers"** beyan edilir; izleme yalnızca ATT onayı varsa
- [ ] Yaş derecelendirmesi anketi (4+)
- [ ] Export compliance: `ITSAppUsesNonExemptEncryption = NO`
- [ ] Destek URL'si (App Store e-posta değil URL ister): `https://www.kahramanapp.com/support` sayfası açılmalı
- [ ] Gizlilik URL'si, EULA (standart Apple EULA)
- [ ] App Review notu: kurulum adımları, otomasyonun nasıl test edileceği, demo hesap gerekmediği bilgisi, farklılık vurgusu (4.3 riskine karşı)
- [ ] TestFlight dahili test → inceleme için gönder

## 14. Google Play Console

- [ ] Uygulama oluştur, paket adı `com.kahramanapp.juiceling`
- [ ] **Kişisel geliştirici hesabıysa:** üretime çıkmadan önce kapalı testte **12 test kullanıcısı × 14 gün** zorunlu. Test grubu şimdiden hazırlanmalı.
- [ ] Abonelikler (aylık, yıllık + 3 gün ücretsiz deneme teklifi) ve tek seferlik ürün (lifetime)
- [ ] RevenueCat: Play service account JSON bağlantısı
- [ ] Data safety formu (Analytics, AdMob, cihaz kimlikleri)
- [ ] İçerik derecelendirmesi (IARC), hedef kitle (13+; çocuklara yönelik değil), "Reklam içerir: Evet"
- [ ] İzin beyanları: foreground service türü (`specialUse`, gerekçesiyle), `SYSTEM_ALERT_WINDOW`, `POST_NOTIFICATIONS`
- [ ] Play'in güncel zorunlu `targetSdk` sürümü kullanılır
- [ ] Imzalama: Play App Signing; upload keystore yedeklenir (kaybolursa güncelleme yapılamaz)
- [ ] AAB yükle → dahili test → kapalı test → üretim

## 15. Yayın öncesi son kontrol

- [ ] Her iki platformda temiz kurulum → onboarding → satın alma → kurulum testi akışı
- [ ] Uçak modunda açılış (sunucu yok, çökme olmamalı)
- [ ] 5 dil + RTL ekran kontrolü
- [ ] Sandbox satın alma, geri yükleme, iptal ve yeniden abone olma
- [ ] 10 dakikalık şarj testi: ısınma ve fps kontrolü
- [ ] Crash yok (Firebase Crashlytics opsiyonel, eklenirse gizlilik etiketleri de güncellenir)
- [ ] Gizlilik politikası sayfası Analytics, AdMob ve RevenueCat'i anıyor (kullanıcı görevi)
- [ ] Sürüm `1.0.0+1`; değişiklik notları 5 dilde

## 16. Lansman sonrası (her hafta)

- 2–3 tarihli dünyanın açılışı + App Store **in-app event** kartı (5 dil)
- RevenueCat Experiments: yıllık plan 49,99 $ ile 34,99 $ karşılaştırması; ardından `paywall_closable` testi
- Her yoruma 48 saat içinde cevap
- Yüz göstermeyen 7–10 sn ekran kayıtları: TikTok, Reels, Shorts
- İki haftada bir güncelleme; anahtar kelime sıralamalarını kontrol et ve metadata'yı ayarla

## Kullanıcının yapması gerekenler (ajan yapamaz)

Apple ve Google hesap işlemleri · Firebase projesi ve config dosyaları · RevenueCat hesabı ve API anahtarları · AdMob hesabı ve app-ads.txt · kahramanapp.com'da `/privacy` güncellemesi ve `/support` sayfası · Play kapalı test kullanıcıları.
