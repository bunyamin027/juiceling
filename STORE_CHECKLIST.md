# Juiceling — Store checklist

Legend: ✅ done · ⏳ in progress · 👤 user task · ⬜ not started

## Before release (code / config)
- ✅ RevenueCat iOS key in `lib/core/config.dart` (`appl_…`)
- 👤 RevenueCat Android key (`goog_…`) — after the Play Console app exists
- 👤 Firebase: add `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json` (analytics + Remote Config stay off until then)
- 👤 AdMob: real app IDs in `ios/Runner/Info.plist` (`GADApplicationIdentifier`) and `AndroidManifest.xml`; rewarded unit IDs in Remote Config `admob_rewarded_ios` / `admob_rewarded_android`. Test IDs are in place now; ads only run when `paywall_closable` = true.
- ✅ app-ads.txt is live at https://www.kahramanapp.com/app-ads.txt (add the AdMob publisher line once AdMob is set up)
- 👤 https://www.kahramanapp.com/support returns 404 — the support URL currently points to https://www.kahramanapp.com/#contact
- 👤 The privacy policy at /privacy does not mention Juiceling, Firebase Analytics or AdMob — add an app section before release
- ✅ `ITSAppUsesNonExemptEncryption = NO`

## App Store Connect
- ✅ App ID / bundle id `com.kahramanapp.juiceling`, App Groups, Push
- ✅ App record "Juiceling" (id 6840650975)
- ✅ Subscription group "Juiceling Pro": monthly $4.99, yearly $49.99 (3-day trial), lifetime $99.99 (non-consumable)
- ✅ Paid Apps Agreement active
- ✅ RevenueCat: In-App Purchase key P9N787C3K4, products, `pro` entitlement, `default` offering
- ✅ Category: Utilities (secondary: Lifestyle)
- ✅ App Privacy labels published
- ✅ Age rating (4+)
- ✅ Privacy URL, support URL, EULA (standard Apple EULA)
- 👤 Paste `store/privacy_policy_juiceling.md` into kahramanapp.com/privacy
- ✅ Metadata, name and subtitle in 5 languages
- ✅ Screenshots 6.3" + iPhone Duo, header/search assets, EN app preview (iPhone only, no iPad)
- ✅ IAP review screenshots, group display name, availability 174 countries (no China)
- ✅ Submitted 2026-11-30: iOS 1.0 (build 2) + 3 IAPs + group — Waiting for Review
- ✅ App Review notes + contact
- ✅ Build 1.0.0 (2) attached to version 1.0
- ✅ App price Free, availability 174 countries (no China), Mac availability off
- ✅ Submit for review (user confirmed)

## Google Play Console (phase 14)
- ✅ Organization account → no 12 testers × 14 days rule
- ✅ App created; store listing 5 languages; category Personalization; contact info
- ✅ App content: privacy, ads, app access (promo codes in build/play_promo_codes_review.csv, not committed), IARC, target audience 13+, data safety, ad ID, gov/finance/health, trader
- ✅ Products: juiceling_monthly (monthly 4.99), juiceling_yearly (yearly 49.99 + trial-3d offer), juiceling_lifetime (99.99)
- ✅ Upload key: ~/Desktop/mobil/android-keys/juiceling/ (back it up!); AAB 1.0.0 (2) in internal-test draft
- ✅ RevenueCat Play app, goog_ key, service account revenuecat@juiceling (JSON in android-keys/juiceling), products → pro + default (purchase check validates after launch)
- ✅ Submitted 2026-12-01: production 1.0.0 (4), 178 countries, FGS declaration with video https://youtube.com/shorts/OmXSIR0-8KI — In review
