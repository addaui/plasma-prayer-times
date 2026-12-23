.pragma library
.import "Adhan.js" as Adhan
.import "Hijri.js" as Hijri

var MIN_GAP_MS = 5 * 60000;

var METHODS = [
    "UmmAlQura",
    "MuslimWorldLeague",
    "Egyptian",
    "Karachi",
    "Dubai",
    "Qatar",
    "Kuwait",
    "MoonsightingCommittee",
    "Singapore",
    "Turkey",
    "Tehran",
    "NorthAmerica"
];

var PRAYER_ORDER = ["fajr", "dhuhr", "asr", "maghrib", "isha"];
var TIMELINE_ORDER = ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"];
var ALL_KEYS = ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"];

function pad2(n) {
    return n < 10 ? "0" + n : "" + n;
}

function dateKey(y, m, d) {
    return y + "-" + pad2(m + 1) + "-" + pad2(d);
}

function emptyState(nowMs, error) {
    return {
        now: nowMs,
        dateKey: "",
        tomorrowDateKey: "",
        locationName: "",
        isValid: false,
        error: error || "invalid",
        today: null,
        tomorrow: null,
        timeline: [],
        next: null,
        current: null,
        progress: 0,
        remainingMin: 0,
        justEntered: false,
        isFriday: false,
        hijri: null
    };
}

function normalizeConfig(cfg) {
    cfg = cfg || {};
    var adj = cfg.adjustments || {};
    return {
        locationName: cfg.locationName ? String(cfg.locationName) : "",
        latitude: Number(cfg.latitude !== undefined ? cfg.latitude : 21.4225),
        longitude: Number(cfg.longitude !== undefined ? cfg.longitude : 39.8262),
        method: METHODS.indexOf(cfg.method) >= 0 ? cfg.method : "UmmAlQura",
        madhab: cfg.madhab === "hanafi" ? "hanafi" : "shafi",
        hijriOffset: isFinite(Number(cfg.hijriOffset)) ? Math.round(Number(cfg.hijriOffset)) : 0,
        adjustments: {
            fajr: Number(adj.fajr) || 0,
            sunrise: Number(adj.sunrise) || 0,
            dhuhr: Number(adj.dhuhr) || 0,
            asr: Number(adj.asr) || 0,
            maghrib: Number(adj.maghrib) || 0,
            isha: Number(adj.isha) || 0
        }
    };
}

function makeParams(lib, cfg) {
    var methodFn = lib.CalculationMethod[cfg.method] || lib.CalculationMethod.UmmAlQura;
    var params = methodFn();
    params.madhab = cfg.madhab === "hanafi" ? lib.Madhab.Hanafi : lib.Madhab.Shafi;
    // The library defaults to Unresolved; use the closest latitude with valid
    // sunrise/sunset so polar-circle locations still produce times.
    params.polarCircleResolution = lib.PolarCircleResolution.AqrabBalad;
    for (var i = 0; i < ALL_KEYS.length; i++) {
        var key = ALL_KEYS[i];
        params.adjustments[key] = cfg.adjustments[key] || 0;
    }
    return params;
}

function isDayValid(ms, allowSmallGaps) {
    for (var i = 0; i < ALL_KEYS.length; i++) {
        var t = ms[ALL_KEYS[i]];
        if (typeof t !== "number" || !isFinite(t)) {
            return false;
        }
    }
    for (var j = 0; j < ALL_KEYS.length - 1; j++) {
        var gap = ms[ALL_KEYS[j + 1]] - ms[ALL_KEYS[j]];
        // High-latitude (polar-circle) substitutes can legitimately produce
        // gaps shorter than five minutes, so only require a positive gap there.
        if (gap <= 0 || (!allowSmallGaps && gap < MIN_GAP_MS)) {
            return false;
        }
    }
    return true;
}

function calcDay(lib, coords, params, date, allowSmallGaps) {
    var pt = new lib.PrayerTimes(coords, date, params);
    var ms = {};
    for (var i = 0; i < ALL_KEYS.length; i++) {
        var key = ALL_KEYS[i];
        var value = pt[key];
        ms[key] = value && typeof value.getTime === "function" ? value.getTime() : NaN;
    }
    if (!isDayValid(ms, allowSmallGaps)) {
        return null;
    }
    return {
        dateKey: dateKey(date.getFullYear(), date.getMonth(), date.getDate()),
        times: ms
    };
}

function computeState(nowMs, rawCfg) {
    if (typeof nowMs !== "number" || !isFinite(nowMs)) {
        return emptyState(0, "invalid_date");
    }
    var cfg = normalizeConfig(rawCfg);
    if (!isFinite(cfg.latitude) || !isFinite(cfg.longitude)
            || cfg.latitude < -90 || cfg.latitude > 90
            || cfg.longitude < -180 || cfg.longitude > 180) {
        return emptyState(nowMs, "invalid_location");
    }

    var lib = Adhan.getLibrary();
    var params = makeParams(lib, cfg);
    var coords = new lib.Coordinates(cfg.latitude, cfg.longitude);
    var today = new Date(nowMs);
    var y = today.getFullYear();
    var m = today.getMonth();
    var d = today.getDate();
    var todayDate = new Date(y, m, d);
    var yesterdayDate = new Date(y, m, d - 1);
    var tomorrowDate = new Date(y, m, d + 1);

    var allowSmallGaps = Math.abs(cfg.latitude) > 66;
    var todayCalc = calcDay(lib, coords, params, todayDate, allowSmallGaps);
    var yesterdayCalc = calcDay(lib, coords, params, yesterdayDate, allowSmallGaps);
    var tomorrowCalc = calcDay(lib, coords, params, tomorrowDate, allowSmallGaps);
    if (!todayCalc || !yesterdayCalc || !tomorrowCalc) {
        return emptyState(nowMs, "invalid_times");
    }

    var kToday = dateKey(y, m, d);
    var kYesterday = yesterdayCalc.dateKey;
    var kTomorrow = tomorrowCalc.dateKey;

    // Current prayer: latest start time at or before now.
    var before = [{ id: "isha", time: yesterdayCalc.times.isha, dateKey: kYesterday }];
    for (var i = 0; i < PRAYER_ORDER.length; i++) {
        var id = PRAYER_ORDER[i];
        before.push({ id: id, time: todayCalc.times[id], dateKey: kToday });
    }
    var current = before[0];
    for (var c = 0; c < before.length; c++) {
        if (before[c].time <= nowMs) {
            current = before[c];
        }
    }

    // Next prayer: earliest start time strictly after now.
    var after = [];
    for (var n = 0; n < PRAYER_ORDER.length; n++) {
        var nid = PRAYER_ORDER[n];
        after.push({ id: nid, time: todayCalc.times[nid], dateKey: kToday });
    }
    after.push({ id: "fajr", time: tomorrowCalc.times.fajr, dateKey: kTomorrow });
    var next = after[after.length - 1];
    for (var a = 0; a < after.length; a++) {
        if (after[a].time > nowMs) {
            next = after[a];
            break;
        }
    }
    next.isTomorrow = next.dateKey === kTomorrow;

    var span = next.time - current.time;
    var progress = span > 0 ? (nowMs - current.time) / span : 0;
    progress = Math.max(0, Math.min(1, progress));
    var remainingMin = Math.max(0, Math.ceil((next.time - nowMs) / 60000));
    var justEntered = nowMs >= current.time && (nowMs - current.time) < 60000;

    var timeline = [];
    for (var t = 0; t < TIMELINE_ORDER.length; t++) {
        var tid = TIMELINE_ORDER[t];
        timeline.push({
            id: tid,
            time: todayCalc.times[tid],
            dateKey: kToday,
            isSunrise: tid === "sunrise",
            isCurrent: current.dateKey === kToday && current.id === tid,
            isNext: next.dateKey === kToday && next.id === tid
        });
    }

    return {
        now: nowMs,
        dateKey: kToday,
        tomorrowDateKey: kTomorrow,
        locationName: cfg.locationName,
        isValid: true,
        error: "",
        today: todayCalc.times,
        tomorrow: tomorrowCalc.times,
        timeline: timeline,
        next: next,
        current: current,
        progress: progress,
        remainingMin: remainingMin,
        justEntered: justEntered,
        isFriday: today.getDay() === 5,
        hijri: Hijri.fromDate(nowMs, cfg.hijriOffset)
    };
}
