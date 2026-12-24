import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const Ar = loadQmlJs(resolve(base, "L10nAr.js"));
const En = loadQmlJs(resolve(base, "L10nEn.js"));
const L10n = loadQmlJs(resolve(base, "L10n.js"), { Ar, En });
// Numbers stay with their unit through a no-break space, which reads as a space.
const make = L10n.make;
L10n.make = (...args) => {
    const l = make(...args), wait = l.countdown;
    return { ...l, countdown: (...a) => wait(...a).replace(/\u00a0/g, " ") };
};

const at = (h, m) => new Date(2026, 11, 23, h, m, 0, 0).getTime();
const fake = (remainingMin, extra = {}) => ({
    justEntered: false,
    remainingMin,
    next: { id: "maghrib", time: at(17, 45), isTomorrow: false },
    current: { id: "asr", time: at(15, 24) },
    isFriday: false,
    ...extra,
});

test("Follow System resolution and fallbacks", () => {
    assert.equal(L10n.resolveLanguage("system", ["de-DE", "ar-SA"]), "ar");
    assert.equal(L10n.resolveLanguage("system", ["zh-Hans-CN"]), "zh");
    assert.equal(L10n.resolveLanguage("system", ["en-GB"]), "en");
    assert.equal(L10n.resolveLanguage("system", ["fr-FR"]), "fr");
    assert.equal(L10n.resolveLanguage("system", ["de-DE"]), "en");
    assert.equal(L10n.resolveLanguage("system", []), "en");
    assert.equal(L10n.resolveLanguage("system", "de_DE:ar_EG"), "ar");
    assert.equal(L10n.resolveLanguage("ar", ["en-US"]), "ar");
    assert.equal(L10n.resolveLanguage("en", ["ar-SA"]), "en");
    assert.equal(L10n.resolveLanguage("unknown", ["ar"]), "ar");
    const supported = L10n.supported();
    assert.deepEqual(supported.map(x => x.id).sort(), ["ar", "en", "es", "fa", "fr", "hi", "id", "tr", "ur", "zh"]);
    assert.equal(supported.find(x => x.id === "ar").nativeName, "العربية");
});

test("time formatting follows language, clock, and digit settings", () => {
    const ar = L10n.make("ar", "auto", false);
    assert.equal(ar.isRtl, true);
    assert.equal(ar.time(at(17, 45)), "٥:٤٥ م");
    assert.equal(ar.time(at(0, 5)), "١٢:٠٥ ص");
    assert.equal(ar.time(at(12, 5)), "١٢:٠٥ م");
    assert.equal(L10n.make("ar", "auto", true).time(at(17, 45)), "١٧:٤٥");
    assert.equal(L10n.make("ar", "western", false).time(at(17, 45)), "5:45 م");

    const en = L10n.make("en", "auto", false);
    assert.equal(en.isRtl, false);
    assert.equal(en.time(at(17, 45)), "5:45 PM");
    assert.equal(en.time(at(0, 5)), "12:05 AM");
    assert.equal(L10n.make("en", "auto", true).time(at(17, 45)), "17:45");
    assert.equal(L10n.make("en", "arabic", true).time(at(17, 45)), "١٧:٤٥");
});

test("list clock omits AM/PM but keeps digits and 24-hour style", () => {
    assert.equal(L10n.make("ar", "auto", false).clock(at(17, 45)), "٥:٤٥");
    assert.equal(L10n.make("en", "auto", false).clock(at(0, 5)), "12:05");
    assert.equal(L10n.make("en", "auto", true).clock(at(17, 45)), "17:45");
});

test("prayer names, Friday, and tomorrow hint", () => {
    const ar = L10n.make("ar", "auto", false);
    assert.equal(ar.prayer("asr"), "العصر");
    assert.equal(ar.prayer("dhuhr"), "الظهر");
    assert.equal(ar.prayer("dhuhr", { isJumuah: true }), "الجمعة");
    assert.equal(ar.prayer("fajr", { tomorrow: true, withTomorrowHint: true }), "فجر الغد");
    assert.equal(ar.prayer("fajr", { tomorrow: true, withTomorrowHint: false }), "الفجر");
    assert.equal(ar.prayer("fajr", { tomorrow: false, withTomorrowHint: true }), "الفجر");

    const en = L10n.make("en", "auto", false);
    assert.equal(en.prayer("asr"), "Asr");
    assert.equal(en.prayer("dhuhr", { isJumuah: true }), "Jumu'ah");
    assert.equal(en.prayer("fajr", { tomorrow: true, withTomorrowHint: true }), "Fajr tomorrow");
});

test("Arabic countdown grammar: dual, plural, and prefix", () => {
    const ar = L10n.make("ar", "auto", false);
    const cases = [
        [60, "بعد ساعة"],
        [120, "بعد ساعتين"],
        [185, "بعد ٣ ساعات و٥ دقائق"],
        [671, "بعد ١١ ساعة و١١ دقيقة"],
        [1, "بعد دقيقة"],
        [2, "بعد دقيقتين"],
        [5, "بعد ٥ دقائق"],
        [83, "بعد ساعة و٢٣ دقيقة"],
    ];
    for (const [minutes, expected] of cases) {
        assert.equal(ar.countdown(fake(minutes), "long", true), expected, `long ${minutes}`);
    }
    assert.equal(ar.countdown(fake(83), "long", false), "ساعة و٢٣ دقيقة");
    assert.equal(ar.countdown(fake(105), "short", true), "بعد ١ س ٤٥ د");
    assert.equal(ar.countdown(fake(23), "short", true), "بعد ٢٣ دقيقة");
    assert.equal(ar.countdown(fake(120), "short", true), "بعد ساعتين");
    assert.equal(ar.countdown(fake(183), "short", false), "٣ س ٣ د");
    assert.equal(ar.countdown(fake(83), "clock", true), "١:٢٣");
    assert.equal(ar.countdown(fake(83), "minutes", true), "بعد ٨٣ دقيقة");
    assert.equal(ar.countdown(fake(83), "until", true), "حتى ٥:٤٥ م");
    assert.equal(ar.countdown(fake(0, { justEntered: false }), "short", true), "الآن");
    assert.equal(ar.countdown(fake(1, { justEntered: true }), "short", true), "الآن");
});

test("English countdown grammar and formats", () => {
    const en = L10n.make("en", "auto", false);
    assert.equal(en.countdown(fake(83), "long", true), "in 1 hour 23 minutes");
    assert.equal(en.countdown(fake(1), "long", true), "in 1 minute");
    assert.equal(en.countdown(fake(2), "long", true), "in 2 minutes");
    assert.equal(en.countdown(fake(120), "long", false), "2 hours");
    assert.equal(en.countdown(fake(105), "short", true), "in 1h 45m");
    assert.equal(en.countdown(fake(23), "short", true), "in 23m");
    assert.equal(en.countdown(fake(83), "clock", true), "1:23");
    assert.equal(en.countdown(fake(1439), "clock", true), "23:59");
    assert.equal(en.countdown(fake(83), "minutes", true), "in 83 minutes");
    assert.equal(en.countdown(fake(83), "until", true), "until 5:45 PM");
    assert.equal(en.countdown(fake(0), "short", true), "Now");
    assert.equal(en.countdown(fake(1, { justEntered: true }), "short", true), "Now");
    for (const format of ["short", "long", "clock", "until", "minutes", "now"]) {
        assert.ok(en.countdownSample(format, true).length > 0, `sample ${format}`);
        assert.ok(L10n.make("ar", "auto", false).countdownSample(format, true).length > 0, `ar sample ${format}`);
    }
});

test("status label handles the entered state", () => {
    const ar = L10n.make("ar", "auto", false);
    const entered = fake(400, { justEntered: true });
    assert.equal(ar.status(entered), "دخل وقت العصر");
    assert.equal(L10n.make("en", "auto", false).status(entered), "Asr time has entered");
    assert.equal(ar.status(fake(400, { justEntered: true, isFriday: true, current: { id: "dhuhr", time: at(12, 20) } })), "دخل وقت الجمعة");
    assert.equal(ar.status(fake(400)), "الصلاة القادمة");
    assert.equal(L10n.make("en", "auto", false).status(fake(400)), "Next prayer");
});

test("Hijri and Gregorian date formatting", () => {
    const ar = L10n.make("ar", "auto", false);
    const en = L10n.make("en", "auto", false);
    const h = { year: 1448, month: 7, day: 14 };
    assert.equal(ar.hijri(h, "long"), "١٤ رجب ١٤٤٨ هـ");
    assert.equal(ar.hijri(h, "short"), "رجب ١٤٤٨ هـ");
    assert.equal(ar.hijri(h, "numeric"), "١٤/٧/١٤٤٨");
    assert.equal(en.hijri(h, "long"), "14 Rajab 1448 AH");
    assert.equal(en.hijri(h, "short"), "Rajab 1448 AH");
    assert.equal(en.hijri(h, "numeric"), "14/7/1448");
    assert.equal(ar.hijri(null, "long"), "");

    const wednesday = new Date(2026, 11, 23, 12).getTime();
    assert.equal(ar.gregorian(wednesday, "weekday"), "الأربعاء");
    assert.equal(ar.gregorian(wednesday, "date"), "٢٣ ديسمبر ٢٠٢٦");
    assert.equal(ar.gregorian(wednesday, "full"), "الأربعاء، ٢٣ ديسمبر ٢٠٢٦");
    assert.equal(en.gregorian(wednesday, "weekday"), "Wednesday");
    assert.equal(en.gregorian(wednesday, "date"), "23 December 2026");
    assert.equal(en.gregorian(wednesday, "full"), "Wednesday, 23 December 2026");
});

test("percent and unknown keys", () => {
    const ar = L10n.make("ar", "auto", false);
    assert.equal(ar.percent(0.755), "٧٦٪".replace("٪", "%"));
    assert.equal(L10n.make("en", "auto", false).percent(0.5), "50%");
    assert.equal(ar.t("does.not.exist"), "does.not.exist");
    assert.equal(ar.digits("0123456789"), "٠١٢٣٤٥٦٧٨٩");
});

test("Every language has every text, with the same placeholders", () => {
    const holes = s => (s.match(/\{\w+\}/g) || []).sort().join();
    for (const cat of L10n.CATALOGS) {
        assert.deepEqual(Object.keys(cat.strings).sort(), Object.keys(En.strings).sort(), cat.id);
        for (const [key, text] of Object.entries(En.strings)) {
            const own = cat.strings[key];
            if (Array.isArray(text)) {
                assert.equal(own.length, text.length, `${cat.id} ${key}`);
                assert.ok(own.every(x => x.length > 0), `${cat.id} ${key}`);
            } else {
                assert.ok(own.length > 0, `${cat.id} ${key}`);
                assert.equal(holes(own), holes(text), `${cat.id} ${key}`);
            }
        }
        for (const key of Object.keys(En.formats)) assert.equal(holes(cat.formats[key]), holes(En.formats[key]), `${cat.id} ${key}`);
    }
});

test("Times, waits and dates follow each language's own order", () => {
    const make = id => L10n.make(id, "auto", false);
    const day = new Date(2026, 11, 24, 15, 24).getTime();
    assert.equal(make("zh").countdown(fake(83), "short", true), "1小时23分后");
    assert.equal(make("zh").gregorian(day, "full"), "2026年12月24日 星期四");
    assert.equal(make("zh").time(day), "下午3:24");
    assert.equal(make("tr").countdown(fake(60), "long", true), "1 saat sonra");
    assert.equal(make("tr").percent(0.5), "%50");
    assert.equal(make("fr").countdown(fake(61), "long", true), "dans 1 heure et 1 minute");
    assert.equal(make("es").gregorian(day, "date"), "24 de diciembre de 2026");
    assert.equal(make("fa").clock(day), "۳:۲۴");
    assert.equal(make("ur").clock(day), "3:24");
    assert.equal(L10n.make("ur", "arabic", false).clock(day), "۳:۲۴");
    assert.equal(L10n.make("fa", "western", false).clock(day), "3:24");
    for (const { id } of L10n.supported()) {
        for (const format of ["short", "long", "clock", "until", "minutes"]) {
            assert.ok(!/[{}]|undefined/.test(make(id).countdown(fake(83), format, true) + make(id).countdownSample(format, true)), `${id} ${format}`);
        }
    }
});
