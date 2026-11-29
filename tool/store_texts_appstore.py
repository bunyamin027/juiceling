# Source of truth for App Store metadata. Run: python3 tool/store_texts_appstore.py
# Writes store/appstore/<lang>/*.txt and checks Apple's limits.
import os

PRIV = "https://www.kahramanapp.com/privacy"
EULA = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"

A = {}

A["en-US"] = dict(
    name="Juiceling: Charging Animation",
    subtitle="Battery Widget & Lock Screen",
    keywords="charger,show,effect,plug,percent,live,activity,dynamic,island,standby,3d,theme,neon,aesthetic,alert",
    promo="Plug in and watch your phone come alive. 110 living 3D charging worlds, a glowing battery percentage, lock screen Live Activity and widgets.",
    description=f"""Plug in your charger and turn your phone into a living world. Juiceling is a full-screen charging animation that fills up with your real battery level.

WHY YOU'LL LOVE IT
• 110 living 3D worlds – neon batteries, juice glasses, rockets, plasma globes, moons, lava lamps and more. New worlds every week.
• A big glowing battery percentage and the time until full, readable from across the room.
• Opens by itself when you plug in (a one-time Shortcuts automation – we walk you through it).
• Lock Screen Live Activity and Dynamic Island show your charge while the phone is locked.
• Battery widgets for the Home Screen, Lock Screen and StandBy.

HEALTHY CHARGING
• Optional alert when you reach 80%.
• Unplug between 80% and 90% three times in a row to unlock a new world early.
• A short weekly charging summary. No spam.

HOW IT WORKS
1. Pick a world you like.
2. Set up the charger automation once (about 30 seconds).
3. Plug in – the show starts. Tilt your phone and the world follows your hand.

JUICELING PRO
Unlock all 110 worlds and every new release.
• Yearly: 3-day free trial, then $49.99 per year
• Monthly: $4.99 per month
• Lifetime: $99.99 one-time purchase
Prices are shown in your local currency in the app and may vary by country.
Payment is charged to your Apple Account at confirmation of purchase. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Your account is charged for renewal within 24 hours before the end of the period. You can manage or cancel subscriptions in your App Store account settings. Any unused part of a free trial is forfeited when you buy a subscription.

Privacy Policy: {PRIV}
Terms of Use (EULA): {EULA}
""",
    notes="Welcome to Juiceling! 110 living charging worlds, Lock Screen Live Activity, battery widgets and healthy charging rewards.",
)

A["tr"] = dict(
    name="Juiceling: Şarj Animasyonu",
    subtitle="Pil Widget ve Kilit Ekranı",
    keywords="batarya,yüzdesi,göstergesi,efekti,aleti,canlı,etkinlik,dinamik,ada,bekleme,3d,tema,neon,uyarı",
    promo="Şarja tak, telefonun canlansın. 110 canlı 3D şarj dünyası, parlayan pil yüzdesi, kilit ekranında Canlı Etkinlik ve widget'lar.",
    description=f"""Şarj aletini tak, telefonun yaşayan bir dünyaya dönüşsün. Juiceling, gerçek pil seviyenle dolan tam ekran bir şarj animasyonu.

NEDEN SEVECEKSİN
• 110 canlı 3D dünya – neon piller, meyve suyu bardakları, roketler, plazma küreleri, aylar, lav lambaları ve daha fazlası. Her hafta yeni dünyalar.
• Odanın öbür ucundan okunan büyük, parlayan pil yüzdesi ve tam dolmaya kalan süre.
• Şarja takınca kendiliğinden açılır (tek seferlik bir Kestirmeler otomasyonu – adım adım gösteriyoruz).
• Kilit ekranında Canlı Etkinlik ve Dinamik Ada ile şarjı telefon kilitliyken de gör.
• Ana ekran, kilit ekranı ve Bekleme modu için pil widget'ları.

SAĞLIKLI ŞARJ
• İstersen %80'e ulaşınca bildirim.
• Şarjı üst üste üç kez %80 ile %90 arasında çıkar, yeni bir dünyayı erken aç.
• Kısa haftalık şarj özeti. Spam yok.

NASIL ÇALIŞIR
1. Beğendiğin dünyayı seç.
2. Şarj otomasyonunu bir kez kur (yaklaşık 30 saniye).
3. Şarja tak – gösteri başlar. Telefonu eğ, dünya elini takip etsin.

JUICELING PRO
110 dünyanın ve her yeni dünyanın kilidini açar.
• Yıllık: 3 gün ücretsiz, ardından yıllık 49,99 $
• Aylık: aylık 4,99 $
• Ömür boyu: tek seferlik 99,99 $
Fiyatlar uygulamada yerel para biriminle gösterilir ve ülkeye göre değişebilir.
Ödeme, satın alma onaylandığında Apple Hesabından alınır. Abonelik, dönem bitiminden en az 24 saat önce iptal edilmezse otomatik olarak yenilenir. Yenileme ücreti dönem bitiminden önceki 24 saat içinde alınır. Aboneliğini App Store hesap ayarlarından yönetebilir veya iptal edebilirsin. Abonelik satın alındığında ücretsiz denemenin kullanılmayan kısmı geçersiz olur.

Gizlilik Politikası: {PRIV}
Kullanım Koşulları (EULA): {EULA}
""",
    notes="Juiceling'e hoş geldin! 110 canlı şarj dünyası, kilit ekranında Canlı Etkinlik, pil widget'ları ve sağlıklı şarj ödülleri.",
)

A["de-DE"] = dict(
    name="Juiceling: Akku Ladeanimation",
    subtitle="Widget & Sperrbildschirm",
    keywords="laden,ladeanzeige,prozent,batterie,ladegerät,effekt,live,aktivität,dynamic,island,standby,3d,neon",
    promo="Einstecken und zusehen, wie dein iPhone lebendig wird. 110 lebendige 3D-Ladewelten, leuchtende Akku-Prozentanzeige, Live-Aktivität und Widgets.",
    description=f"""Steck dein Ladekabel ein und dein iPhone wird zu einer lebendigen Welt. Juiceling ist eine Vollbild-Ladeanimation, die sich mit deinem echten Akkustand füllt.

DARUM WIRST DU ES LIEBEN
• 110 lebendige 3D-Welten – Neon-Akkus, Saftgläser, Raketen, Plasmakugeln, Monde, Lavalampen und mehr. Jede Woche neue Welten.
• Eine große, leuchtende Akku-Prozentanzeige und die Zeit bis voll – auch aus der Ferne gut lesbar.
• Startet von selbst beim Einstecken (einmalige Kurzbefehle-Automation – wir zeigen dir jeden Schritt).
• Live-Aktivität auf dem Sperrbildschirm und in der Dynamic Island zeigt den Ladestand, auch wenn das iPhone gesperrt ist.
• Akku-Widgets für Home-Bildschirm, Sperrbildschirm und StandBy.

GESUNDES LADEN
• Optionale Mitteilung bei 80 %.
• Dreimal hintereinander zwischen 80 % und 90 % abstecken – und eine neue Welt früher freischalten.
• Kurze Wochenübersicht. Kein Spam.

SO FUNKTIONIERT'S
1. Wähle eine Welt, die dir gefällt.
2. Richte die Lade-Automation einmal ein (ca. 30 Sekunden).
3. Einstecken – die Show beginnt. Neig dein iPhone und die Welt folgt deiner Hand.

JUICELING PRO
Schaltet alle 110 Welten und jede neue Welt frei.
• Jährlich: 3 Tage gratis, danach 49,99 $ pro Jahr
• Monatlich: 4,99 $ pro Monat
• Lebenslang: 99,99 $ einmalig
Die Preise werden in der App in deiner Landeswährung angezeigt und können je nach Land abweichen.
Die Zahlung wird bei Kaufbestätigung über deinen Apple Account abgerechnet. Abos verlängern sich automatisch, sofern sie nicht mindestens 24 Stunden vor Ablauf des Zeitraums gekündigt werden. Die Verlängerung wird innerhalb von 24 Stunden vor Ablauf berechnet. Abos verwaltest oder kündigst du in den Einstellungen deines App Store-Accounts. Ein ungenutzter Teil eines Gratis-Tests verfällt mit dem Kauf eines Abos.

Datenschutz: {PRIV}
Nutzungsbedingungen (EULA): {EULA}
""",
    notes="Willkommen bei Juiceling! 110 lebendige Ladewelten, Live-Aktivität auf dem Sperrbildschirm, Akku-Widgets und Belohnungen für gesundes Laden.",
)

A["fr-FR"] = dict(
    name="Juiceling: Animation de Charge",
    subtitle="Widget Batterie & Verrouillage",
    keywords="chargeur,recharge,pourcentage,écran,effet,activité,direct,dynamic,island,veille,3d,thème,néon,alerte",
    promo="Branche ton chargeur et regarde ton iPhone prendre vie. 110 mondes 3D animés, pourcentage de batterie lumineux, Activité en direct et widgets.",
    description=f"""Branche ton chargeur et ton iPhone devient un monde vivant. Juiceling est une animation de charge plein écran qui se remplit avec ton vrai niveau de batterie.

POURQUOI TU VAS ADORER
• 110 mondes 3D vivants – batteries néon, verres de jus, fusées, boules plasma, lunes, lampes à lave et plus encore. De nouveaux mondes chaque semaine.
• Un grand pourcentage de batterie lumineux et le temps restant avant la charge complète, lisible de loin.
• S'ouvre tout seul quand tu branches ton iPhone (une automatisation Raccourcis à créer une seule fois – on te guide pas à pas).
• Activité en direct sur l'écran verrouillé et dans la Dynamic Island pour suivre la charge même verrouillé.
• Widgets batterie pour l'écran d'accueil, l'écran verrouillé et le mode En veille.

RECHARGE SAINE
• Alerte optionnelle à 80 %.
• Débranche entre 80 % et 90 % trois fois de suite pour débloquer un nouveau monde en avance.
• Un court résumé hebdomadaire. Pas de spam.

COMMENT ÇA MARCHE
1. Choisis un monde.
2. Crée l'automatisation du chargeur une seule fois (environ 30 secondes).
3. Branche – le spectacle commence. Incline ton iPhone et le monde suit ta main.

JUICELING PRO
Débloque les 110 mondes et toutes les nouveautés.
• Annuel : 3 jours gratuits, puis 49,99 $ par an
• Mensuel : 4,99 $ par mois
• À vie : 99,99 $ en un seul paiement
Les prix sont affichés dans ta devise locale dans l'app et peuvent varier selon le pays.
Le paiement est débité de ton compte Apple à la confirmation de l'achat. L'abonnement se renouvelle automatiquement sauf annulation au moins 24 heures avant la fin de la période en cours. Le renouvellement est facturé dans les 24 heures précédant la fin de la période. Tu peux gérer ou annuler tes abonnements dans les réglages de ton compte App Store. Toute partie inutilisée d'un essai gratuit est perdue lors de l'achat d'un abonnement.

Politique de confidentialité : {PRIV}
Conditions d'utilisation (EULA) : {EULA}
""",
    notes="Bienvenue dans Juiceling ! 110 mondes de charge animés, Activité en direct sur l'écran verrouillé, widgets batterie et récompenses de recharge saine.",
)

A["ar-SA"] = dict(
    name="Juiceling: انيميشن الشحن",
    subtitle="ودجت البطارية وشاشة القفل",
    keywords="شحن,شاحن,نسبة,مؤشر,تأثير,نشاط,مباشر,جزيرة,ديناميكية,ثلاثي,الأبعاد,نيون,تنبيه,ثيم,بطاريه,انميشن",
    promo="اشحن هاتفك وشاهده ينبض بالحياة. 110 عوالم شحن ثلاثية الأبعاد، نسبة بطارية متوهجة، نشاط مباشر على شاشة القفل وودجت.",
    description=f"""صِل الشاحن وحوّل هاتفك إلى عالم حيّ. Juiceling انيميشن شحن بملء الشاشة يمتلئ بمستوى بطاريتك الحقيقي.

لماذا ستحبه
• 110 عوالم حيّة ثلاثية الأبعاد – بطاريات نيون، أكواب عصير، صواريخ، كرات بلازما، أقمار، مصابيح حمم والمزيد. عوالم جديدة كل أسبوع.
• نسبة بطارية كبيرة ومتوهجة والوقت المتبقي حتى الامتلاء، واضحة من بعيد.
• يفتح تلقائيًا عند توصيل الشاحن (أتمتة اختصارات تُعدّ مرة واحدة – نرشدك خطوة بخطوة).
• نشاط مباشر على شاشة القفل وفي الجزيرة الديناميكية لمتابعة الشحن والهاتف مقفل.
• ودجت للبطارية على الشاشة الرئيسية وشاشة القفل ووضع الاستعداد.

شحن صحي
• تنبيه اختياري عند 80٪.
• افصل الشاحن بين 80٪ و90٪ ثلاث مرات متتالية لفتح عالم جديد مبكرًا.
• ملخص أسبوعي قصير. بلا إزعاج.

كيف يعمل
1. اختر العالم الذي يعجبك.
2. أعدّ أتمتة الشاحن مرة واحدة (نحو 30 ثانية).
3. صِل الشاحن – يبدأ العرض. أمِل هاتفك ويتبع العالم يدك.

Juiceling Pro
يفتح جميع العوالم الـ110 وكل عالم جديد.
• سنوي: 3 أيام مجانًا، ثم 49.99 $ سنويًا
• شهري: 4.99 $ شهريًا
• مدى الحياة: 99.99 $ دفعة واحدة
تُعرض الأسعار بعملتك المحلية داخل التطبيق وقد تختلف حسب الدولة.
يُخصم المبلغ من حساب Apple عند تأكيد الشراء. يتجدد الاشتراك تلقائيًا ما لم يُلغَ قبل 24 ساعة على الأقل من نهاية الفترة الحالية، ويُحتسب التجديد خلال 24 ساعة قبل نهاية الفترة. يمكنك إدارة الاشتراكات أو إلغاؤها من إعدادات حساب App Store. يسقط أي جزء غير مستخدم من الفترة التجريبية المجانية عند شراء اشتراك.

سياسة الخصوصية: {PRIV}
شروط الاستخدام (EULA): {EULA}
""",
    notes="مرحبًا بك في Juiceling! 110 عوالم شحن حيّة، نشاط مباشر على شاشة القفل، ودجت للبطارية ومكافآت الشحن الصحي.",
)

LIMITS = dict(name=30, subtitle=30, keywords=100, promo=170, description=4000, notes=4000)
FILES = dict(name="name.txt", subtitle="subtitle.txt", keywords="keywords.txt", promo="promotional_text.txt",
             description="description.txt", notes="release_notes.txt")

if __name__ == "__main__":
    root = os.path.join(os.path.dirname(__file__), "..", "store", "appstore")
    ok = True
    for lang, d in A.items():
        os.makedirs(os.path.join(root, lang), exist_ok=True)
        indexed = set((d["name"] + " " + d["subtitle"]).lower().replace(":", " ").replace(",", " ").replace("&", " ").split())
        kws = d["keywords"].split(",")
        dup = [k for k in kws if k in indexed]
        if " " in d["keywords"] or dup or len(set(kws)) != len(kws):
            ok = False
            print(f"  ! {lang} keywords: spaces/duplicates {dup}")
        for k, f in FILES.items():
            v = d[k].strip()
            n = len(v)
            flag = "OK" if n <= LIMITS[k] else "TOO LONG"
            if n > LIMITS[k]:
                ok = False
            print(f"{lang:6} {k:12} {n:5}/{LIMITS[k]:<5} {flag}")
            open(os.path.join(root, lang, f), "w").write(v + "\n")
    print("ALL OK" if ok else "FIX NEEDED")
