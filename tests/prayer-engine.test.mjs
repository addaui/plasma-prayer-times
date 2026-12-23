process.env.TZ = "Asia/Riyadh";

import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const Adhan = loadQmlJs(resolve(base, "Adhan.js"));
const HijriData = loadQmlJs(resolve(base, "HijriData.js"));
const Hijri = loadQmlJs(resolve(base, "Hijri.js"), { HijriData });
const PE = loadQmlJs(resolve(base, "PrayerEngine.js"), { Adhan, Hijri });
const Ar = loadQmlJs(resolve(base, "L10nAr.js"));
const En = loadQmlJs(resolve(base, "L10nEn.js"));
const L10n = loadQmlJs(resolve(base, "L10n.js"), { Ar, En });

const MAKKAH = {
    latitude: 21.4225,
    longitude: 39.8262,
    method: "UmmAlQura",
    madhab: "shafi",
    hijriOffset: 0,
    adjustments: {},
};
const local = (y, m, d, h, min = 0, s = 0) => new Date(y, m - 1, d, h, min, s).getTime();
const hm = ms => [new Date(ms).getHours(), new Date(ms).getMinutes()];

test("method list exposes the 12 named methods", () => {
    assert.equal(PE.METHODS.length, 12);
    for (const id of ["UmmAlQura", "MuslimWorldLeague", "Egyptian", "Karachi", "Dubai", "Qatar", "Kuwait", "MoonsightingCommittee", "Singapore", "Turkey", "Tehran", "NorthAmerica"]) {
        assert.ok(PE.METHODS.includes(id), id);
    }
});

test("Makkah Umm al-Qura times for 2026-12-23", () => {
    const state = PE.computeState(local(2026, 12, 23, 16, 0), MAKKAH);
    assert.equal(state.isValid, true);
    assert.equal(state.error, "");
    assert.deepEqual(hm(state.today.fajr), [5, 33]);
    assert.deepEqual(hm(state.today.sunrise), [6, 55]);
    assert.deepEqual(hm(state.today.dhuhr), [12, 20]);
    assert.deepEqual(hm(state.today.asr), [15, 24]);
    assert.deepEqual(hm(state.today.maghrib), [17, 45]);
    assert.deepEqual(hm(state.today.isha), [19, 15]);

    assert.equal(state.current.id, "asr");
    assert.equal(state.next.id, "maghrib");
    assert.equal(state.next.isTomorrow, false);
    assert.equal(state.remainingMin, 105);
    assert.ok(Math.abs(state.progress - 36 / 141) < 1e-9);
    assert.equal(state.justEntered, false);
    assert.equal(state.isFriday, false);
    assert.deepEqual(state.hijri, { year: 1448, month: 7, day: 14 });
    assert.equal(state.dateKey, "2026-12-23");

    assert.deepEqual(state.timeline.map(x => x.id), ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"]);
    const flags = Object.fromEntries(state.timeline.map(x => [x.id, { next: x.isNext, current: x.isCurrent, sunrise: x.isSunrise }]));
    assert.equal(flags.maghrib.next, true);
    assert.equal(flags.asr.current, true);
    assert.equal(flags.sunrise.sunrise, true);
    assert.equal(flags.sunrise.next, false);
});

test("just after a prayer enters: justEntered true and transient status", () => {
    const state = PE.computeState(local(2026, 12, 23, 5, 33, 30), MAKKAH);
    assert.equal(state.current.id, "fajr");
    assert.equal(state.next.id, "dhuhr");
    assert.equal(state.justEntered, true);
    assert.equal(state.remainingMin, 407);
    assert.equal(state.progress, (30 * 1000) / (state.today.dhuhr - state.today.fajr));
    const ar = L10n.make("ar", "auto", false);
    const en = L10n.make("en", "auto", false);
    assert.equal(ar.countdown(state, "short", true), "الآن");
    assert.equal(ar.status(state), "دخل وقت الفجر");
    assert.equal(en.status(state), "Fajr time has entered");

    // One minute later the transient state ends.
    const after = PE.computeState(local(2026, 12, 23, 5, 34, 0), MAKKAH);
    assert.equal(after.justEntered, false);
    assert.equal(en.status(after), "Next prayer");
});

test("after midnight but before Fajr: current is yesterday's Isha, next is today's Fajr", () => {
    const state = PE.computeState(local(2026, 12, 23, 1, 0), MAKKAH);
    assert.equal(state.current.id, "isha");
    assert.equal(state.current.dateKey, "2026-12-22");
    assert.equal(state.next.id, "fajr");
    assert.equal(state.next.dateKey, "2026-12-23");
    assert.equal(state.next.isTomorrow, false);
    assert.equal(state.remainingMin, 273);
    assert.ok(state.progress > 0.5 && state.progress < 1);
    assert.equal(state.timeline.some(x => x.isCurrent), false);
    assert.equal(state.timeline.find(x => x.id === "fajr").isNext, true);
});

test("after Isha: next is tomorrow's Fajr and progress spans the night", () => {
    const state = PE.computeState(local(2026, 12, 23, 19, 16), MAKKAH);
    assert.equal(state.current.id, "isha");
    assert.equal(state.current.dateKey, "2026-12-23");
    assert.equal(state.next.id, "fajr");
    assert.equal(state.next.dateKey, "2026-12-24");
    assert.equal(state.next.isTomorrow, true);
    assert.equal(state.remainingMin, 618);
    assert.ok(state.progress > 0 && state.progress < 0.05);
    assert.equal(state.timeline.some(x => x.isNext), false);
    const l10n = L10n.make("ar", "auto", false);
    assert.equal(l10n.prayer(state.next.id, { tomorrow: true, withTomorrowHint: true }), "فجر الغد");
    assert.equal(l10n.prayer(state.next.id, { tomorrow: true, withTomorrowHint: false }), "الفجر");
});

test("Friday marks Jumu'ah for Dhuhr", () => {
    const state = PE.computeState(local(2026, 12, 25, 13, 0), MAKKAH);
    assert.equal(state.isFriday, true);
    assert.equal(state.current.id, "dhuhr");
    assert.equal(L10n.make("ar", "auto", false).prayer(state.current.id, { isJumuah: state.isFriday }), "الجمعة");
    assert.equal(L10n.make("en", "auto", false).prayer(state.current.id, { isJumuah: state.isFriday }), "Jumu'ah");
});

test("madhab, adjustments, hijri offset, and location name are applied", () => {
    const shafi = PE.computeState(local(2026, 12, 23, 16, 0), MAKKAH);
    const hanafi = PE.computeState(local(2026, 12, 23, 16, 0), { ...MAKKAH, madhab: "hanafi" });
    assert.ok(hanafi.today.asr > shafi.today.asr + 10 * 60000, "Hanafi Asr is later");

    const adjusted = PE.computeState(local(2026, 12, 23, 16, 0), {
        ...MAKKAH,
        locationName: "Riyadh",
        hijriOffset: 1,
        adjustments: { fajr: -4, asr: 6, isha: 3 },
    });
    assert.equal(adjusted.isValid, true);
    assert.equal(adjusted.today.fajr, shafi.today.fajr - 4 * 60000);
    assert.equal(adjusted.today.asr, shafi.today.asr + 6 * 60000);
    assert.equal(adjusted.today.isha, shafi.today.isha + 3 * 60000);
    assert.equal(adjusted.today.maghrib, shafi.today.maghrib);
    assert.equal(adjusted.locationName, "Riyadh");
    assert.deepEqual(adjusted.hijri, { year: 1448, month: 7, day: 15 });
});

test("DST, date-line, and polar-circle locations remain valid", () => {
    const london = PE.computeState(local(2026, 3, 29, 12, 0), {
        latitude: 51.5074, longitude: -0.1278, method: "MuslimWorldLeague", madhab: "shafi",
    });
    assert.equal(london.isValid, true);
    assert.ok(london.next && london.next.id);

    const auckland = PE.computeState(local(2026, 12, 23, 12, 0), {
        latitude: -36.8485, longitude: 174.7633, method: "MuslimWorldLeague", madhab: "shafi",
    });
    assert.equal(auckland.isValid, true);
    assert.ok(auckland.next && auckland.next.id);

    for (const [iso, label] of [[local(2026, 6, 21, 12), "summer"], [local(2026, 12, 21, 12), "winter"]]) {
        const tromso = PE.computeState(iso, {
            latitude: 69.6492, longitude: 18.9553, method: "MuslimWorldLeague", madhab: "shafi",
        });
        assert.equal(tromso.isValid, true, `Tromsø ${label}`);
        assert.ok(tromso.next && tromso.next.id, `Tromsø ${label} next`);
    }
});

test("invalid input returns invalid state without throwing", () => {
    assert.equal(PE.computeState(local(2026, 12, 23, 16, 0), { ...MAKKAH, latitude: 100 }).error, "invalid_location");
    assert.equal(PE.computeState(local(2026, 12, 23, 16, 0), { ...MAKKAH, longitude: -181 }).error, "invalid_location");
    assert.equal(PE.computeState(local(2026, 12, 23, 16, 0), { ...MAKKAH, latitude: "abc" }).error, "invalid_location");
    assert.equal(PE.computeState(NaN, MAKKAH).error, "invalid_date");

    // Dhuhr pushed into Asr leaves a gap below five minutes.
    const conflicting = PE.computeState(local(2026, 12, 23, 16, 0), {
        ...MAKKAH, adjustments: { dhuhr: 180 },
    });
    assert.equal(conflicting.isValid, false);
    assert.equal(conflicting.error, "invalid_times");
    assert.equal(conflicting.next, null);
    assert.deepEqual(conflicting.timeline, []);
    assert.equal(conflicting.hijri, null);
});

test("unknown method falls back to Umm al-Qura and missing adjustments default to zero", () => {
    const fallback = PE.computeState(local(2026, 12, 23, 16, 0), { ...MAKKAH, method: "Nope" });
    const regular = PE.computeState(local(2026, 12, 23, 16, 0), MAKKAH);
    assert.equal(fallback.isValid, true);
    assert.equal(fallback.today.fajr, regular.today.fajr);
    assert.equal(fallback.today.isha, regular.today.isha);
});
