# Kararlar
- Durum yönetimi: provider + ChangeNotifier.
- İkon kökteydi, assets/icon_b_mascot.svg altına taşındı.
- Android minSdk 26; iOS deployment target 17.0; iPad kapalı (TARGETED_DEVICE_FAMILY = 1).
- purchases_flutter ^11.0.6'ya sabitlendi: 12.0.0 için gereken PurchasesHybridCommon 21.0.0 CocoaPods'ta yok. Pod yayınlanınca yükselt.
- Android: compileSdk 37, AGP 9.1.0, Gradle 9.3.1, core library desugaring açık (flutter_local_notifications gerektiriyor).
- Pod komutları LANG=en_US.UTF-8 ile çalıştırılmalı (Ruby 4 encoding hatası).
- iOS imzalama ekibi diğer projelerle aynı: ZS89AATCJ2.
- AdMob test app ID'leri Info.plist ve AndroidManifest'e eklendi (yoksa SDK açılışta çöküyor). Gerçek ID'ler Faz 8'de.
- Engine.geometry şimdilik 'battery' shader'ını kullanıyor (neon 3D pil, kullanıcı referansı üzerine). Diğer motorlar da somut, şarjı anlatan objelere dönüştürülecek.
- Somut obje motorları: geometry→pil, physics→hız göstergesi, orbit→enerji reaktörü, voxel→plazma küresi. Eski orbit/glass/voxel/physics kodları yedek olarak duruyor.
- growth→neon kelebekler, wave→neon şimşek (şarj seviyesini birebir gösterir).
- liquid→meyve suyu bardağı, particles→kum saati, city→roket, sky→ay evreleri, parallax→lav lambası, retro→piksel kalpler. Eski soyut shader'lar silindi.
- iOS: JuicelingWidgets eklentisi (Live Activity + pil widget'ı) xcodeproj gem'i ile eklendi; App Group group.com.kahramanapp.juiceling, Push capability (aps-environment) Runner'da. Live Activity ilerlemesi ProgressView(timerInterval:) ile tahmini dolma saatine doğru sistem tarafından ilerletiliyor (uygulama kilitliyken askıda kaldığı için).
- Şarj gösterisi açıkken wakelock 15 sn'de bir ve her resume'da yeniden uygulanıyor (otomasyonla arka planda başlatılınca düşüyordu).
- Android canlı duvar kâğıdı: Kotlin WallpaperService + OpenGL ES 3.0; shader'lar tool/gen_gles_shaders.py ile shaders/ klasöründen üretiliyor (shader değişince yeniden çalıştır). Yarım çözünürlük, 30 fps (pil tasarrufunda 15). Hız göstergesinde kadran rakamları Android duvar kâğıdında yok. Emülatör: juiceling_test (API 36 arm64).
- Faz 4: kurallar lib/features/rewards/reward_engine.dart (saf, test/rewards_test.dart). Ödül = tarihli dünyalardan sıradakini erken açar. %80 bildirimi tahmini süreye göre planlanır (iOS'ta uygulama askıdayken güncellenemez); haftalık özet her açılışta bir sonraki Pazar 19:00'a planlanır. iOS'ta oturum bitişi uygulama öne gelince kaydedilir (bitiş seviyesi o anki seviye).
- Faz 5: onboarding (lib/features/onboarding), paywall şimdilik yer tutucu (lib/features/paywall/paywall_page.dart, Faz 6'da değişecek). Kurulum testi sırasında otomasyon sinyali SetupTestPage'e yönlendirilir. Puan isteği ilk şarj gösterisinin 20. saniyesinde, bir kez. ATT/UMP Faz 8'e bırakıldı.
- Faz 6: RevenueCat anahtarları lib/core/config.dart'ta yer tutucu (REPLACE_ME). Anahtar yokken mağaza devre dışı, fiyatlar '—', CTA pasif; debug'da 'Devam (debug)' kilidi açar. Remote Config (paywall_closable) Firebase dosyaları yokken varsayılan false. Ücretsiz modda 3 dünya: kFreeWorlds (pil, meyve suyu, ay). Anahtarlar gelene kadar release sürümü telefona kurulmamalı (hard paywall geçilemez).

## Phase 8 — Analytics & ads (2026-11-29)
- `lib/core/analytics.dart`: Firebase Analytics wrapper; no-op until `GoogleService-Info.plist` / `google-services.json` are added. Events: onboarding_step, paywall_view, trial_start, purchase, restore, world_select, setup_test_result, charge_session, reward_unlock.
- `lib/core/ads.dart`: rewarded ads only, started only when `paywall_closable` is true and user isn't Pro. Order: UMP consent → ATT → MobileAds.initialize. Unit IDs from Remote Config `admob_rewarded_ios` / `admob_rewarded_android` (test IDs in debug or when empty).
- Reward: a rewarded ad opens the locked world for 24 h (`Rewards.unlockWithAd`, persisted in `ad_unlocked`).
- iOS: NSUserTrackingUsageDescription (5 languages via InfoPlist.strings), SKAdNetworkItems, CFBundleLocalizations.
- Still to do (user): add Firebase config files, real AdMob app IDs in Info.plist/AndroidManifest, publish app-ads.txt.

## Phase 9 — Localization (2026-11-29)
- All 5 ARB files have the same keys; no hard-coded UI text left (brand names "Juiceling"/"Kahramanapp" stay as is).
- Language can be overridden in Settings (`AppPrefs.locale`); scheduled notifications and the Android channel name follow it.
- RTL checked in the simulator (gallery, settings, rewards, charging show). Chevrons/sliders mirror; the big HUD number stays LTR ("83%") by design.
- Arabic "progressOf" uses "{done} من {total}" to avoid the bidi-reversed "3 / 0".
- Store texts are produced in Phase 11.

## Phase 10 — Icon & splash (2026-11-29)
- Source: assets/icon_b_mascot.svg → assets/icon/icon_1024.png (RGB, no alpha), play_store_512.png, adaptive_fg.png (mascot in safe zone, bg #FFEBCB), splash_logo.png.
- Generated with flutter_launcher_icons + flutter_native_splash (config in pubspec.yaml). Splash: mascot on #FFEBCB.

## Phase 12 — Screenshots (2026-11-29)
- `lib/dev/screenshot_studio.dart` (debug only, entered with `--dart-define=SHOTS=<abs dir>`; optional `SHOTS_ONLY=ios_6.9,android_phone,feature`). Renders live shaders into exact store sizes.
- Output `store/screenshots/`: ios_6.9 (1320×2868), ios_6.5 (1284×2778), android_phone (1080×1920) × 5 languages × 6 frames + Play feature graphic 1024×500 per language. All RGB PNG.
- iOS frames: world / Lock Screen Live Activity / 110 worlds / auto-open / widgets & StandBy / rewards. Android swaps in auto-open, live wallpaper and big % (no iOS-only features).
