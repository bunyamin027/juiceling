# Juiceling — ASO notes

Generated from `tool/store_texts_appstore.py` and `tool/store_texts_play.py` (edit there, re-run; both check the store limits).

## Strategy
- **Target the plain searches people actually type**, in each language's own words (not translations):
  - EN: charging animation, charging screen, battery widget, battery percentage, live wallpaper (Play)
  - TR: şarj animasyonu, şarj ekranı, pil yüzdesi, batarya, canlı duvar kağıdı (Play)
  - DE: Ladeanimation, Akku, Ladeanzeige, Ladebildschirm, Live-Hintergrund (Play)
  - FR: animation de charge, batterie, écran de charge, pourcentage, fond d'écran animé (Play)
  - AR: انيميشن الشحن, شحن, البطارية, شاشة الشحن, خلفية متحركة (Play)
- **Title = brand + #1 search term** ("Juiceling: Charging Animation"). The brand is short so the main term fits in 30 characters.
- **App Store** indexes name + subtitle + keyword field together: no word is repeated across the three, keywords are single words (Apple combines them, e.g. "charger" + "show"), no spaces, singular forms.
- **Google Play** has no keyword field: the main terms appear naturally 3–5 times in title + short + full description. No keyword lists (policy risk).

## Platform accuracy (App Review 2.3.1 / Play metadata policy)
- iOS texts mention only iOS features: Shortcuts automation, Live Activity, Dynamic Island, widgets (Home, Lock Screen, StandBy). **No "live wallpaper" on iOS.**
- Play texts mention Android features: automatic charging screen, live wallpaper. **No widget, Live Activity or StandBy claims on Android.**
- No claims we can't measure: no "battery saver", "boost", "faster charging" (stated explicitly on Play).

## Subscription text (required)
- App Store description has the full auto-renew disclosure, USD reference prices, and the Privacy and EULA links.
- On Play, the Billing UI shows prices; the description says how to cancel.

## After launch
- Check rankings for the main terms 2–4 weeks after release. Swap low-performing keywords (e.g. `aesthetic`, `neon`) for terms that show impressions in App Store Connect › App Analytics › Sources.
- Promotional text (170) can change without review; use it for new world drops.
