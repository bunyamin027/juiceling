# Source of truth for Google Play metadata. Run: python3 tool/store_texts_play.py
# Writes store/googleplay/<lang>/*.txt and checks Play's limits.
# Play indexes title, short and full description: main terms appear naturally 3–5 times, no keyword lists.
import os

PRIV = "https://www.kahramanapp.com/privacy"

P = {}

P["en-US"] = dict(
    title="Juiceling: Charging Animation",
    short="3D charging screen and live wallpaper with battery percentage. Opens on plug-in.",
    full=f"""Plug in your charger and watch your phone come alive. Juiceling is a full-screen charging animation that fills up with your real battery level – and it starts by itself the moment you plug in.

★ 110 LIVING 3D CHARGING WORLDS
Neon batteries, juice glasses, rockets, plasma globes, moons, lava lamps, speed gauges and more. Every charging animation reacts to your battery percentage, and new worlds arrive every week.

★ OPENS AUTOMATICALLY WHEN CHARGING
Connect the charger and the charging screen appears on its own. Unplug and it steps aside.

★ LIVE WALLPAPER
Set any world as your live wallpaper. It moves with your tilt and fills up with your battery level.

★ BIG, GLOWING BATTERY PERCENTAGE
A clean battery indicator with the time until full, readable from across the room. Tilt the phone and the 3D world follows your hand.

★ HEALTHY CHARGING
• Optional alert when the battery reaches 80%.
• Unplug between 80% and 90% three times in a row to unlock a new world early.
• A short weekly charging summary. No spam.
• Night dimming keeps the charging screen gentle in the dark.

HOW IT WORKS
1. Pick a charging animation you like.
2. Allow the app to open over other apps (one tap – we show you where).
3. Plug in – the show starts.

JUICELING PRO
Unlock all 110 worlds and every new release: yearly with a 3-day free trial, monthly, or a one-time lifetime purchase. Prices are shown in the app in your local currency. Subscriptions renew automatically until cancelled; cancel anytime in Google Play › Payments & subscriptions.

Juiceling does not claim to save battery or speed up charging – it simply makes charging beautiful.

Privacy Policy: {PRIV}
Questions or ideas? kahramandev01@gmail.com
""",
    notes="Welcome to Juiceling! 110 living charging animations, live wallpaper, automatic charging screen and healthy charging rewards.",
)

P["tr-TR"] = dict(
    title="Juiceling: Şarj Animasyonu",
    short="Pil yüzdeli 3D şarj ekranı ve canlı duvar kağıdı. Şarja takınca kendisi açılır.",
    full=f"""Şarj aletini tak, telefonun canlansın. Juiceling, gerçek pil seviyenle dolan tam ekran bir şarj animasyonu – ve şarja taktığın anda kendiliğinden başlar.

★ 110 CANLI 3D ŞARJ DÜNYASI
Neon piller, meyve suyu bardakları, roketler, plazma küreleri, aylar, lav lambaları, hız göstergeleri ve daha fazlası. Her şarj animasyonu pil yüzdene tepki verir ve her hafta yeni dünyalar gelir.

★ ŞARJA TAKINCA OTOMATİK AÇILIR
Şarj aletini bağla, şarj ekranı kendiliğinden gelsin. Çıkarınca kenara çekilir.

★ CANLI DUVAR KAĞIDI
İstediğin dünyayı canlı duvar kağıdı yap. Telefonu eğdikçe hareket eder, pil seviyenle dolar.

★ BÜYÜK, PARLAYAN PİL YÜZDESİ
Tam dolmaya kalan süreyle birlikte, odanın öbür ucundan okunan sade bir pil göstergesi. Telefonu eğ, 3D dünya elini takip etsin.

★ SAĞLIKLI ŞARJ
• İstersen pil %80'e ulaşınca bildirim.
• Şarjı üst üste üç kez %80 ile %90 arasında çıkar, yeni bir dünyayı erken aç.
• Kısa haftalık şarj özeti. Spam yok.
• Gece karartma, karanlıkta şarj ekranını göz yormayacak hale getirir.

NASIL ÇALIŞIR
1. Beğendiğin şarj animasyonunu seç.
2. Diğer uygulamaların üzerinde açılma iznini ver (tek dokunuş – yerini gösteriyoruz).
3. Şarja tak – gösteri başlar.

JUICELING PRO
110 dünyanın ve her yeni dünyanın kilidini açar: 3 gün ücretsiz denemeli yıllık, aylık ya da tek seferlik ömür boyu. Fiyatlar uygulamada yerel para biriminle gösterilir. Abonelik iptal edilene kadar otomatik yenilenir; Google Play › Ödemeler ve abonelikler bölümünden istediğin zaman iptal edebilirsin.

Juiceling pil tasarrufu ya da hızlı şarj iddiasında bulunmaz – sadece şarjı güzelleştirir.

Gizlilik Politikası: {PRIV}
Soru ya da fikir: kahramandev01@gmail.com
""",
    notes="Juiceling'e hoş geldin! 110 canlı şarj animasyonu, canlı duvar kağıdı, otomatik şarj ekranı ve sağlıklı şarj ödülleri.",
)

P["de-DE"] = dict(
    title="Juiceling: Akku Ladeanimation",
    short="3D-Ladebildschirm & Live-Hintergrund mit Akku-Prozent. Startet beim Einstecken.",
    full=f"""Steck das Ladekabel ein und sieh zu, wie dein Handy lebendig wird. Juiceling ist eine Vollbild-Ladeanimation, die sich mit deinem echten Akkustand füllt – und sie startet von selbst, sobald du einsteckst.

★ 110 LEBENDIGE 3D-LADEWELTEN
Neon-Akkus, Saftgläser, Raketen, Plasmakugeln, Monde, Lavalampen, Tachos und mehr. Jede Ladeanimation reagiert auf deine Akku-Prozentanzeige, und jede Woche kommen neue Welten dazu.

★ ÖFFNET SICH AUTOMATISCH BEIM LADEN
Ladegerät anschließen und der Ladebildschirm erscheint von selbst. Abstecken und er macht Platz.

★ LIVE-HINTERGRUND
Mach jede Welt zu deinem Live-Hintergrundbild. Er bewegt sich mit deinem Handy und füllt sich mit deinem Akkustand.

★ GROSSE, LEUCHTENDE AKKUANZEIGE
Eine klare Ladeanzeige mit der Zeit bis voll, auch aus der Ferne lesbar. Neig dein Handy und die 3D-Welt folgt deiner Hand.

★ GESUNDES LADEN
• Optionale Mitteilung bei 80 % Akku.
• Dreimal hintereinander zwischen 80 % und 90 % abstecken – und eine neue Welt früher freischalten.
• Kurze Wochenübersicht. Kein Spam.
• Nachtdimmung hält den Ladebildschirm im Dunkeln sanft.

SO FUNKTIONIERT'S
1. Wähle eine Ladeanimation, die dir gefällt.
2. Erlaube „Über anderen Apps einblenden“ (ein Tipp – wir zeigen dir wo).
3. Einstecken – die Show beginnt.

JUICELING PRO
Schaltet alle 110 Welten und jede neue Welt frei: jährlich mit 3 Tagen Gratis-Test, monatlich oder einmalig lebenslang. Die Preise werden in der App in deiner Landeswährung angezeigt. Abos verlängern sich automatisch bis zur Kündigung; kündige jederzeit unter Google Play › Zahlungen und Abos.

Juiceling verspricht weder Akku-Sparen noch schnelleres Laden – es macht das Laden einfach schön.

Datenschutz: {PRIV}
Fragen oder Ideen? kahramandev01@gmail.com
""",
    notes="Willkommen bei Juiceling! 110 lebendige Ladeanimationen, Live-Hintergrund, automatischer Ladebildschirm und Belohnungen für gesundes Laden.",
)

P["fr-FR"] = dict(
    title="Juiceling: Animation de Charge",
    short="Écran de charge 3D, fond d'écran animé et % de batterie. S'ouvre en branchant.",
    full=f"""Branche ton chargeur et regarde ton téléphone prendre vie. Juiceling est une animation de charge plein écran qui se remplit avec ton vrai niveau de batterie – et elle démarre toute seule dès que tu branches ton téléphone.

★ 110 MONDES DE CHARGE 3D VIVANTS
Batteries néon, verres de jus, fusées, boules plasma, lunes, lampes à lave, compteurs de vitesse et plus encore. Chaque animation de charge réagit à ton pourcentage de batterie, et de nouveaux mondes arrivent chaque semaine.

★ S'OUVRE AUTOMATIQUEMENT EN CHARGE
Branche le chargeur et l'écran de charge apparaît tout seul. Débranche et il s'efface.

★ FOND D'ÉCRAN ANIMÉ
Fais de n'importe quel monde ton fond d'écran animé. Il bouge quand tu inclines ton téléphone et se remplit avec ton niveau de batterie.

★ GRAND POURCENTAGE DE BATTERIE LUMINEUX
Un indicateur de batterie clair avec le temps restant avant la charge complète, lisible de loin. Incline ton téléphone et le monde 3D suit ta main.

★ RECHARGE SAINE
• Alerte optionnelle quand la batterie atteint 80 %.
• Débranche entre 80 % et 90 % trois fois de suite pour débloquer un nouveau monde en avance.
• Un court résumé hebdomadaire. Pas de spam.
• Le mode nuit atténue l'écran de charge dans le noir.

COMMENT ÇA MARCHE
1. Choisis une animation de charge.
2. Autorise l'affichage par-dessus les autres applis (un seul geste – on te montre où).
3. Branche – le spectacle commence.

JUICELING PRO
Débloque les 110 mondes et toutes les nouveautés : annuel avec 3 jours d'essai gratuit, mensuel ou achat unique à vie. Les prix sont affichés dans l'app dans ta devise locale. L'abonnement se renouvelle automatiquement jusqu'à résiliation ; annule à tout moment dans Google Play › Paiements et abonnements.

Juiceling ne prétend pas économiser la batterie ni accélérer la recharge – il rend simplement la recharge plus belle.

Politique de confidentialité : {PRIV}
Questions ou idées ? kahramandev01@gmail.com
""",
    notes="Bienvenue dans Juiceling ! 110 animations de charge vivantes, fond d'écran animé, écran de charge automatique et récompenses de recharge saine.",
)

P["ar"] = dict(
    title="Juiceling: انيميشن الشحن",
    short="شاشة شحن ثلاثية الأبعاد وخلفية متحركة مع نسبة البطارية. تفتح تلقائيًا عند الشحن.",
    full=f"""صِل الشاحن وشاهد هاتفك ينبض بالحياة. Juiceling انيميشن شحن بملء الشاشة يمتلئ بمستوى بطاريتك الحقيقي – ويبدأ تلقائيًا لحظة توصيل الشاحن.

★ 110 عوالم شحن حيّة ثلاثية الأبعاد
بطاريات نيون، أكواب عصير، صواريخ، كرات بلازما، أقمار، مصابيح حمم، عدادات سرعة والمزيد. كل انيميشن شحن يتفاعل مع نسبة البطارية، وتصل عوالم جديدة كل أسبوع.

★ تفتح تلقائيًا عند الشحن
صِل الشاحن وتظهر شاشة الشحن وحدها. افصل الشاحن فتختفي.

★ خلفية متحركة
اجعل أي عالم خلفية متحركة لهاتفك. تتحرك مع إمالة الهاتف وتمتلئ بمستوى بطاريتك.

★ نسبة بطارية كبيرة ومتوهجة
مؤشر بطارية واضح مع الوقت المتبقي حتى الامتلاء، يُقرأ من بعيد. أمِل هاتفك ويتبع العالم الثلاثي الأبعاد يدك.

★ شحن صحي
• تنبيه اختياري عند وصول البطارية إلى 80٪.
• افصل الشاحن بين 80٪ و90٪ ثلاث مرات متتالية لفتح عالم جديد مبكرًا.
• ملخص أسبوعي قصير. بلا إزعاج.
• التعتيم الليلي يجعل شاشة الشحن مريحة في الظلام.

كيف يعمل
1. اختر انيميشن الشحن الذي يعجبك.
2. اسمح بالظهور فوق التطبيقات الأخرى (لمسة واحدة – نريك مكانها).
3. صِل الشاحن – يبدأ العرض.

Juiceling Pro
يفتح جميع العوالم الـ110 وكل عالم جديد: سنوي مع تجربة مجانية 3 أيام، أو شهري، أو شراء واحد مدى الحياة. تُعرض الأسعار داخل التطبيق بعملتك المحلية. يتجدد الاشتراك تلقائيًا حتى إلغائه؛ يمكنك الإلغاء في أي وقت من Google Play › الدفعات والاشتراكات.

لا يدّعي Juiceling توفير البطارية أو تسريع الشحن – بل يجعل الشحن أجمل فقط.

سياسة الخصوصية: {PRIV}
أسئلة أو أفكار؟ kahramandev01@gmail.com
""",
    notes="مرحبًا بك في Juiceling! 110 انيميشن شحن حيّ، خلفية متحركة، شاشة شحن تلقائية ومكافآت الشحن الصحي.",
)

LIMITS = dict(title=30, short=80, full=4000, notes=500)
FILES = dict(title="title.txt", short="short_description.txt", full="full_description.txt", notes="release_notes.txt")

if __name__ == "__main__":
    root = os.path.join(os.path.dirname(__file__), "..", "store", "googleplay")
    ok = True
    for lang, d in P.items():
        os.makedirs(os.path.join(root, lang), exist_ok=True)
        for k, f in FILES.items():
            v = d[k].strip()
            n = len(v)
            if n > LIMITS[k]:
                ok = False
            print(f"{lang:6} {k:6} {n:5}/{LIMITS[k]:<5} {'OK' if n <= LIMITS[k] else 'TOO LONG'}")
            open(os.path.join(root, lang, f), "w").write(v + "\n")
    print("ALL OK" if ok else "FIX NEEDED")
