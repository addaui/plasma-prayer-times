.pragma library

var id = "ar";
var nativeName = "العربية";
var direction = "rtl";

var strings = {
    title: "مواقيت الصلاة",
    nextPrayer: "الصلاة القادمة",
    timeRemaining: "الوقت المتبقي",
    entered: "دخل وقت {prayer}",
    now: "الآن",
    until: "حتى",
    inPrefix: "بعد ",
    ago: "قبل {duration}",
    tomorrow: "غدًا",
    defaultLocation: "مكة المكرمة",
    myLocation: "موقعي",
    hijriSuffix: "هـ",
    am: "ص",
    pm: "م",
    dateSeparator: "، ",

    "notify.atTitle": "حان وقت {prayer}",
    "notify.atBody": "دخل وقت الصلاة.",
    "notify.preTitle": "باقي {duration} على {prayer}",
    "notify.preBody": "تذكير بموعد الصلاة.",
    "notify.duaTitle": "دعاء",
    "notify.afterAthan": "الدعاء بعد الأذان",
    "athan.stop": "أوقف الأذان",
    "athan.playing": "أذان {prayer}",
    "notify.testTitle": "إشعار تجريبي من مواقيت الصلاة",
    "notify.testBody": "الإشعارات تعمل. يمكنك تفعيل تذكيرات الصلاة من إعدادات الواجهة.",

    "status.errorTitle": "تعذّر حساب مواقيت الصلاة",
    "status.invalid_times": "تعديلات الدقائق تترك وقتًا قصيرًا جدًا بين الصلوات. راجع تعديلات الصلاة في الإعدادات.",
    "status.invalid_location": "الموقع المحفوظ غير صالح. أدخل خط عرض وخط طول صحيحين في الإعدادات.",
    "status.invalid_date": "تعذّرت قراءة التاريخ الحالي.",
    "status.generic": "راجع إعدادات الصلاة وحاول مرة أخرى.",
    "status.emptyTitle": "لا يوجد ما يُعرض بعد",
    "status.emptyBody": "أضف عناصر من إعدادات الواجهة ← التخطيط.",
    "status.openSettings": "افتح الإعدادات",

    "prayer.fajr": "الفجر",
    "prayer.sunrise": "الشروق",
    "prayer.dhuhr": "الظهر",
    "prayer.jumuah": "الجمعة",
    "prayer.asr": "العصر",
    "prayer.maghrib": "المغرب",
    "prayer.isha": "العشاء",
    "prayer.fajrTomorrow": "فجر الغد",

    hijriMonths: [
        "محرم", "صفر", "ربيع الأول", "ربيع الآخر",
        "جمادى الأولى", "جمادى الآخرة", "رجب", "شعبان",
        "رمضان", "شوال", "ذو القعدة", "ذو الحجة"
    ],
    gregorianMonths: [
        "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
        "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"
    ],
    weekdays: ["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"],

    "method.UmmAlQura": "أم القرى، مكة المكرمة",
    "method.MuslimWorldLeague": "رابطة العالم الإسلامي",
    "method.Egyptian": "الهيئة المصرية العامة للمساحة",
    "method.Karachi": "جامعة العلوم الإسلامية بكراتشي",
    "method.Dubai": "دبي",
    "method.Qatar": "قطر",
    "method.Kuwait": "الكويت",
    "method.MoonsightingCommittee": "لجنة رؤية الهلال",
    "method.Singapore": "سنغافورة",
    "method.Turkey": "تركيا (ديانت)",
    "method.Tehran": "طهران",
    "method.NorthAmerica": "أمريكا الشمالية (ISNA)",

    "group.prayer": "الصلاة",
    "group.time": "الوقت",
    "group.progress": "التقدم",
    "group.meta": "التواريخ والمكان",
    "group.visual": "العناصر البصرية",

    "el.nextIcon": "أيقونة الصلاة",
    "el.nextName": "اسم الصلاة",
    "el.nextTime": "وقت الصلاة",
    "el.countdown": "الوقت المتبقي",
    "el.progress": "شريط التقدم",
    "el.prayerList": "قائمة الصلوات",
    "el.label": "نص ثابت",
    "el.hijriDate": "التاريخ الهجري",
    "el.gregorianDate": "التاريخ الميلادي",
    "el.location": "الموقع",
    "el.customText": "نص مخصص",
    "el.ornament": "زخرفة",
    "el.divider": "فاصل",
    "el.dua": "دعاء",

    "prop.size": "الحجم",
    "prop.emphasis": "الإبراز",
    "prop.format": "الصيغة",
    "prop.prefix": "إضافة «بعد»",
    "prop.variant": "الشكل",
    "prop.thickness": "السماكة",
    "prop.showPercent": "إظهار النسبة",
    "prop.orientation": "الاتجاه",
    "prop.content": "المحتوى",
    "prop.showSunrise": "إظهار الشروق",
    "prop.highlightNext": "تمييز الصلاة القادمة",
    "prop.showTomorrowHint": "قول «فجر الغد» بعد العشاء",
    "prop.style": "الصيغة",
    "prop.text": "النص",
    "prop.showSource": "إظهار المصدر",
    "prop.fit": "عند ضيق المساحة",
    "prop.direction": "الاتجاه",
    "prop.align": "المحاذاة",
    "prop.gap": "المسافة",

    "opt.xs": "صغير جدًا",
    "opt.s": "صغير",
    "opt.m": "متوسط",
    "opt.l": "كبير",
    "opt.xl": "كبير جدًا",
    "opt.xxl": "ضخم",
    "opt.primary": "أساسي",
    "opt.muted": "باهت",
    "opt.accent": "مميز",
    "opt.countShort": "مختصر · ١ س ٢٣ د",
    "opt.countClock": "ساعة · ١:٢٣",
    "opt.countUntil": "حتى الوقت · حتى ٣:٤٧ م",
    "opt.countLong": "طويل · ساعة و٢٣ دقيقة",
    "opt.countMinutes": "إجمالي الدقائق · ٨٣ دقيقة",
    "opt.line": "خط",
    "opt.ring": "حلقة",
    "opt.arc": "مسار الشمس",
    "opt.auto": "تلقائي",
    "opt.horizontal": "أفقي",
    "opt.vertical": "عمودي",
    "opt.nameTime": "الاسم والوقت",
    "opt.iconNameTime": "أيقونة واسم ووقت",
    "opt.name": "الاسم فقط",
    "opt.time": "الوقت فقط",
    "opt.icon": "الأيقونة فقط",
    "opt.iconTime": "أيقونة ووقت",
    "opt.keep": "إبقاء",
    "opt.hideTight": "إخفاء عند الضيق",
    "opt.labelNext": "الصلاة القادمة",
    "opt.labelRemaining": "الوقت المتبقي",
    "opt.labelTitle": "العنوان",
    "opt.labelStatus": "الحالة · تتغير عند الدخول",
    "opt.fmtLong": "طويل",
    "opt.fmtShort": "مختصر",
    "opt.fmtNumeric": "رقمي",
    "opt.weekday": "اليوم",
    "opt.date": "التاريخ",
    "opt.full": "اليوم والتاريخ",
    "opt.badge": "شارة التطبيق",
    "opt.star": "نجمة ثمانية",
    "opt.arch": "قوس المحراب",
    "opt.crescent": "هلال",
    "opt.row": "صف",
    "opt.column": "عمود",
    "opt.start": "البداية",
    "opt.center": "الوسط",
    "opt.end": "النهاية",
    "opt.stretch": "تمديد"
};

function hourPart(n, digits) {
    if (n === 1) return "ساعة";
    if (n === 2) return "ساعتين";
    if (n >= 3 && n <= 10) return digits(n) + " ساعات";
    return digits(n) + " ساعة";
}

function minutePart(n, digits) {
    if (n === 1) return "دقيقة";
    if (n === 2) return "دقيقتين";
    if (n >= 3 && n <= 10) return digits(n) + " دقائق";
    return digits(n) + " دقيقة";
}

function formatHM(hours, minutes, short, digits) {
    if (short) {
        // Under an hour there is room for the real word; abbreviate only pairs.
        if (hours === 0) return minutes > 0 ? minutePart(minutes, digits) : digits(0) + " دقيقة";
        if (minutes === 0) return hourPart(hours, digits);
        return digits(hours) + " س " + digits(minutes) + " د";
    }
    var parts = [];
    if (hours > 0) parts.push(hourPart(hours, digits));
    if (minutes > 0) parts.push(minutePart(minutes, digits));
    if (parts.length === 0) return digits(0) + " دقيقة";
    return parts.join(" و");
}
