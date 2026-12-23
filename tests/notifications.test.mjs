process.env.TZ = "Asia/Riyadh";

import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const Notifications = loadQmlJs(resolve(base, "Notifications.js"));
const Adhan = loadQmlJs(resolve(base, "Adhan.js"));
const Hijri = loadQmlJs(resolve(base, "Hijri.js"), { HijriData: loadQmlJs(resolve(base, "HijriData.js")) });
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
const local = (y, m, d, h, min = 0, s = 0, ms = 0) => new Date(y, m - 1, d, h, min, s, ms).getTime();
const stateAt = ms => PE.computeState(ms, MAKKAH);
const OPTS = { enabled: true, atTime: true, preMinutes: 10 };

test("at-time event fires exactly once when the tick crosses Maghrib", () => {
    const before = local(2026, 12, 23, 17, 44, 59, 500);
    const after = local(2026, 12, 23, 17, 45, 0, 500);
    let state = stateAt(after);
    let events = Notifications.dueEvents(after, before, state, OPTS);
    assert.equal(events.length, 1);
    assert.equal(events[0].kind, "at");
    assert.equal(events[0].id, "maghrib");
    assert.equal(events[0].time, state.today.maghrib);
    assert.equal(events[0].dateKey, "2026-12-23");
    assert.equal(events[0].isTomorrow, false);
    assert.equal(events[0].isFriday, false);
    assert.ok(Notifications.eventKey(events[0]).startsWith("at:maghrib:2026-12-23"));

    // The next tick does not fire it again.
    const after2 = local(2026, 12, 23, 17, 45, 1, 500);
    assert.deepEqual(Notifications.dueEvents(after2, after, stateAt(after2), OPTS), []);
});

test("pre-reminder fires before the prayer, not at it", () => {
    const before = local(2026, 12, 23, 17, 34, 59);
    const after = local(2026, 12, 23, 17, 35, 0);
    let events = Notifications.dueEvents(after, before, stateAt(after), OPTS);
    assert.equal(events.length, 1);
    assert.equal(events[0].kind, "pre");
    assert.equal(events[0].id, "maghrib");
    assert.equal(events[0].preMinutes, 10);
    assert.ok(Notifications.eventKey(events[0]).startsWith("pre:maghrib:2026-12-23:10"));
    assert.deepEqual(Notifications.dueEvents(after, before, stateAt(after), { ...OPTS, preMinutes: 0 }), []);
    assert.deepEqual(Notifications.dueEvents(after, before, stateAt(after), { ...OPTS, enabled: false }), []);
});

test("atTime=false suppresses the at-time event but keeps the pre-reminder", () => {
    const preEvents = Notifications.dueEvents(local(2026, 12, 23, 17, 35), local(2026, 12, 23, 17, 34, 59), stateAt(local(2026, 12, 23, 17, 35)), { ...OPTS, atTime: false });
    assert.equal(preEvents.length, 1);
    assert.equal(preEvents[0].kind, "pre");
    const atEvents = Notifications.dueEvents(local(2026, 12, 23, 17, 45), local(2026, 12, 23, 17, 44, 59), stateAt(local(2026, 12, 23, 17, 45)), { ...OPTS, atTime: false });
    assert.deepEqual(atEvents, []);
});

test("a long jump over both thresholds sends only the at-time event", () => {
    const before = local(2026, 12, 23, 17, 30, 0);
    const after = local(2026, 12, 23, 17, 46, 0);
    const events = Notifications.dueEvents(after, before, stateAt(after), OPTS);
    assert.deepEqual(events.map(e => e.kind), ["at"]);
    assert.equal(events[0].id, "maghrib");
});

test("no events when disabled, invalid, or no time has passed", () => {
    const now = local(2026, 12, 23, 17, 45, 0);
    const prev = local(2026, 12, 23, 17, 44, 59);
    assert.deepEqual(Notifications.dueEvents(now, prev, stateAt(now), { enabled: false }), []);
    assert.deepEqual(Notifications.dueEvents(now, now, stateAt(now), OPTS), []);
    assert.deepEqual(Notifications.dueEvents(now, prev, { isValid: false }, OPTS), []);
    assert.deepEqual(Notifications.dueEvents(NaN, prev, stateAt(now), OPTS), []);
    assert.deepEqual(Notifications.dueEvents(now, prev, null, OPTS), []);
    // Only five prayers + tomorrow Fajr are candidates; sunrise never notifies.
    const sunrise = stateAt(now).today.sunrise;
    assert.deepEqual(Notifications.dueEvents(sunrise + 100, sunrise - 100, stateAt(sunrise + 100), OPTS), []);
});

test("tomorrow's Fajr pre-reminder can fire before midnight", () => {
    // Use a 6-hour pre-reminder so its pre-threshold for tomorrow's Fajr falls
    // on the previous evening (the widget UI only allows 0–60 minutes).
    const anchor = local(2026, 12, 23, 23, 30, 0);
    const anchorState = stateAt(anchor);
    const preAt = anchorState.tomorrow.fajr - 360 * 60000;
    assert.ok(preAt < local(2026, 12, 24, 0, 0, 0), "pre-threshold is before midnight");
    const before = preAt - 500;
    const after = preAt + 500;
    const state = stateAt(after);
    const events = Notifications.dueEvents(after, before, state, { enabled: true, atTime: true, preMinutes: 360 });
    assert.equal(events.length, 1);
    assert.equal(events[0].kind, "pre");
    assert.equal(events[0].id, "fajr");
    assert.equal(events[0].isTomorrow, true);
    assert.equal(events[0].dateKey, "2026-12-24");

    // At tomorrow's Fajr (now Dec 24) it is today's Fajr, not tomorrow's.
    const dayState = stateAt(local(2026, 12, 24, 12, 0, 0));
    const fajr = dayState.today.fajr;
    const atNow = fajr + 500;
    const atEvents = Notifications.dueEvents(atNow, fajr - 500, stateAt(atNow), OPTS);
    assert.equal(atEvents.length, 1);
    assert.equal(atEvents[0].kind, "at");
    assert.equal(atEvents[0].id, "fajr");
    assert.equal(atEvents[0].isTomorrow, false);
    assert.equal(atEvents[0].dateKey, "2026-12-24");
});

test("Friday Dhuhr carries isFriday and notification text is localized", () => {
    const dayState = stateAt(local(2026, 12, 25, 12, 0, 0));
    assert.equal(dayState.isFriday, true);
    const dhuhr = dayState.today.dhuhr;
    const now = dhuhr + 500;
    const events = Notifications.dueEvents(now, dhuhr - 500, stateAt(now), OPTS);
    assert.equal(events.length, 1);
    assert.equal(events[0].id, "dhuhr");
    assert.equal(events[0].isFriday, true);

    const ar = L10n.make("ar", "auto", false);
    const en = L10n.make("en", "auto", false);
    const nameAr = ar.prayer(events[0].id, { isJumuah: events[0].isFriday, tomorrow: false, withTomorrowHint: false });
    assert.equal(nameAr, "الجمعة");
    assert.equal(ar.template("notify.atTitle", { prayer: nameAr }), "حان وقت الجمعة");
    assert.equal(ar.t("notify.atBody"), "دخل وقت الصلاة.");
    assert.equal(ar.template("notify.preTitle", { prayer: "العصر", duration: ar.duration(10, false) }), "باقي ١٠ دقائق على العصر");
    assert.equal(ar.template("notify.preTitle", { prayer: "الفجر", duration: ar.duration(2, false) }), "باقي دقيقتين على الفجر");
    assert.equal(ar.template("notify.preTitle", { prayer: "المغرب", duration: ar.duration(60, false) }), "باقي ٦٠ دقيقة على المغرب");

    assert.equal(en.template("notify.atTitle", { prayer: "Asr" }), "Asr time");
    assert.equal(en.t("notify.atBody"), "The prayer time has entered.");
    assert.equal(en.template("notify.preTitle", { prayer: "Asr", duration: en.duration(10, false) }), "Asr in 10 minutes");
    assert.equal(en.template("notify.preTitle", { prayer: "Fajr", duration: en.duration(1, false) }), "Fajr in 1 minute");
    assert.equal(en.template("notify.preTitle", { prayer: "Fajr tomorrow", duration: en.duration(10, false) }), "Fajr tomorrow in 10 minutes");
});
