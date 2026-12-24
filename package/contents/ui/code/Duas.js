.pragma library

// Duas from the Quran, and from hadiths graded sahih or hasan on HadeethEnc
// (hadeethenc.com), all in Sunni collections. The verses are unchanged excerpts of
// the Tanzil Quran Text, Copyright (C) 2007-2021 Tanzil Project, CC BY 3.0,
// https://tanzil.net. The Arabic is quoted exactly; the English gives the meaning.
// The other languages show the Arabic: a meaning needs a checked translation.

function quran(ar, en, surahAr, surahEn, ref) {
    return { ar: ar, en: en, sourceAr: "سورة " + surahAr + "، " + ref.split(":")[1], sourceEn: "Quran " + ref + " (" + surahEn + ")" };
}

function hadith(ar, en, sourceAr, sourceEn) {
    return { ar: ar, en: en, sourceAr: sourceAr, sourceEn: sourceEn };
}

var LIST = [
    quran("رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ",
        "Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.", "البقرة", "Al-Baqarah", "2:201"),
    quran("رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً ۚ إِنَّكَ أَنْتَ الْوَهَّابُ",
        "Our Lord, do not let our hearts turn away after You have guided us, and grant us mercy from Yourself. You are the Giver.", "آل عمران", "Al Imran", "3:8"),
    quran("رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا",
        "Our Lord, forgive us our sins and our excesses, and make our steps firm.", "آل عمران", "Al Imran", "3:147"),
    quran("رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ",
        "Our Lord, we have wronged ourselves. If You do not forgive us and have mercy on us, we will surely be among the losers.", "الأعراف", "Al-A'raf", "7:23"),
    quran("رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي ۚ رَبَّنَا وَتَقَبَّلْ دُعَاءِ",
        "My Lord, make me one who keeps up prayer, and my descendants too. Our Lord, accept my prayer.", "إبراهيم", "Ibrahim", "14:40"),
    quran("رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ",
        "Our Lord, forgive me, my parents and the believers on the Day the reckoning comes.", "إبراهيم", "Ibrahim", "14:41"),
    quran("رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا",
        "My Lord, have mercy on them both, as they raised me when I was small.", "الإسراء", "Al-Isra", "17:24"),
    quran("رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا",
        "Our Lord, grant us mercy from Yourself and guide us rightly in our affair.", "الكهف", "Al-Kahf", "18:10"),
    quran("رَبِّ زِدْنِي عِلْمًا",
        "My Lord, increase me in knowledge.", "طه", "Ta-Ha", "20:114"),
    quran("لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ",
        "There is no god but You. Glory be to You. I have been one of the wrongdoers.", "الأنبياء", "Al-Anbiya", "21:87"),
    quran("رَبِّ اغْفِرْ وَارْحَمْ وَأَنْتَ خَيْرُ الرَّاحِمِينَ",
        "My Lord, forgive and have mercy. You are the best of the merciful.", "المؤمنون", "Al-Mu'minun", "23:118"),
    quran("رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا",
        "Our Lord, grant us joy in our spouses and children, and make us an example for those who are mindful of You.", "الفرقان", "Al-Furqan", "25:74"),
    quran("رَبِّ هَبْ لِي حُكْمًا وَأَلْحِقْنِي بِالصَّالِحِينَ",
        "My Lord, grant me wisdom and join me with the righteous.", "الشعراء", "Ash-Shu'ara", "26:83"),
    quran("رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ",
        "My Lord, I am in need of whatever good You send down to me.", "القصص", "Al-Qasas", "28:24"),
    quran("رَبَّنَا عَلَيْكَ تَوَكَّلْنَا وَإِلَيْكَ أَنَبْنَا وَإِلَيْكَ الْمَصِيرُ",
        "Our Lord, in You we trust, to You we turn, and to You is the final return.", "الممتحنة", "Al-Mumtahanah", "60:4"),
    quran("رَبَّنَا أَتْمِمْ لَنَا نُورَنَا وَاغْفِرْ لَنَا ۖ إِنَّكَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ",
        "Our Lord, complete our light for us and forgive us. You have power over all things.", "التحريم", "At-Tahrim", "66:8"),
    hadith("اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ",
        "O Allah, help me to remember You, to thank You and to worship You well.", "رواه أبو داود والنسائي وأحمد", "Abu Dawud, an-Nasa'i and Ahmad"),
    hadith("اللهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي",
        "O Allah, set right my religion, which protects my affairs; set right my worldly life, where I live; and set right my Hereafter, to which I return.", "رواه مسلم", "Muslim"),
    hadith("اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ",
        "O Allah, I ask You for well-being in this world and the Hereafter.", "رواه أبو داود والنسائي وابن ماجه وأحمد", "Abu Dawud, an-Nasa'i, Ibn Majah and Ahmad"),
    hadith("اللهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ، وَتَحَوُّلِ عَافِيَتِكَ، وَفُجَاءَةِ نِقْمَتِكَ، وَجَمِيعِ سَخَطِكَ",
        "O Allah, I seek refuge in You from losing Your blessing, from the loss of the well-being You gave, from Your sudden punishment and from all that angers You.", "رواه مسلم", "Muslim"),
    hadith("اللَّهُمَّ اكْفِنِي بِحَلاَلِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ",
        "O Allah, let what You made lawful be enough for me instead of what You forbade, and by Your favor free me from needing anyone but You.", "رواه الترمذي", "At-Tirmidhi"),
    hadith("يَا مُقَلِّبَ القُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ",
        "O Turner of hearts, keep my heart firm in Your religion.", "رواه الترمذي وأحمد", "At-Tirmidhi and Ahmad"),
    hadith("اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ مُنْكَرَاتِ الأَخْلاَقِ وَالأَعْمَالِ وَالأَهْوَاءِ",
        "O Allah, I seek refuge in You from bad character, bad deeds and bad desires.", "رواه الترمذي", "At-Tirmidhi"),
    hadith("سُبْحَانَ اللهِ الْعَظِيمِ، سُبْحَانَ اللهِ وَبِحَمْدِهِ",
        "Glory be to Allah, the Most Great. Glory and praise be to Allah.", "متفق عليه", "Al-Bukhari and Muslim")
];

var AFTER_ATHAN = hadith("اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلاَةِ القَائِمَةِ، آتِ مُحَمَّدًا الوَسِيلَةَ وَالفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ",
    "O Allah, Lord of this perfect call and of the prayer about to be established, grant Muhammad al-Wasilah and al-Fadilah, and raise him to the praised station You promised him.",
    "رواه البخاري", "Al-Bukhari");

function hash(text) {
    var h = 2166136261;
    for (var i = 0; i < text.length; i++) {
        h = Math.imul(h ^ text.charCodeAt(i), 16777619);
    }
    h = Math.imul(h ^ (h >>> 15), 2246822507);
    h = Math.imul(h ^ (h >>> 13), 3266489909);
    return ((h ^ (h >>> 16)) >>> 0) / 4294967296; // 0..1
}

function dayOf(ms) {
    var d = new Date(ms);
    return d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate();
}

// The whole list in a random order for that day, so a day never repeats one
// until all were shown.
function orderFor(day) {
    var order = LIST.map(function (_, i) { return i; });
    for (var i = order.length - 1; i > 0; i--) {
        var j = Math.floor(hash(day + "/" + i) * (i + 1));
        var t = order[i];
        order[i] = order[j];
        order[j] = t;
    }
    return order;
}

function inLanguage(dua, lang) {
    var english = lang === "en";
    var rtl = lang === "ar" || lang === "fa" || lang === "ur";
    return { text: english ? dua.en : dua.ar, source: rtl ? dua.sourceAr : dua.sourceEn, arabic: !english, rtl: rtl };
}

// `allowed`: the places in LIST to choose from, when not every dua has room.
function forHour(ms, allowed) {
    var order = orderFor(dayOf(ms));
    if (allowed && allowed.length > 0) {
        order = order.filter(function (i) { return allowed.indexOf(i) >= 0; });
    }
    return LIST[order[new Date(ms).getHours() % order.length]];
}

// The duas that fit on one line of `room`, given each one's width. When only a
// few do, longer ones may join in smaller letters; with none, the shortest.
function fitting(widths, room) {
    var best = [];
    [1, 0.85, 0.7].forEach(function (smaller) {
        if (best.length < 6) {
            best = widths.map(function (_, i) { return i; }).filter(function (i) { return widths[i] * smaller <= room; });
        }
    });
    return best.length > 0 ? best : [widths.indexOf(Math.min.apply(null, widths))];
}

// Random moments, one in each equal part of the day's window. They depend only
// on the date and the settings, so restarting Plasma neither repeats nor skips.
function scheduleFor(ms, count, fromHour, toHour) {
    count = Math.max(1, Math.min(LIST.length, Math.round(count)));
    var d = new Date(ms);
    var start = new Date(d.getFullYear(), d.getMonth(), d.getDate(), fromHour).getTime();
    var end = new Date(d.getFullYear(), d.getMonth(), d.getDate(), toHour).getTime();
    if (!(end > start)) {
        return [];
    }
    var day = dayOf(ms);
    var order = orderFor(day);
    var part = (end - start) / count;
    var out = [];
    for (var i = 0; i < count; i++) {
        out.push({ time: Math.floor(start + part * (i + 0.1 + 0.8 * hash(day + "#" + i))), dua: LIST[order[i]] });
    }
    return out;
}

// The dua due in (previousMs, nowMs]. After sleep only a recent one is shown.
function due(nowMs, previousMs, options) {
    if (!options || !options.enabled || !(previousMs < nowMs)) {
        return null;
    }
    var list = scheduleFor(nowMs, options.count, options.from, options.to);
    for (var i = list.length - 1; i >= 0; i--) {
        if (list[i].time > previousMs && list[i].time <= nowMs) {
            return nowMs - list[i].time <= 600000 ? list[i].dua : null;
        }
    }
    return null;
}
