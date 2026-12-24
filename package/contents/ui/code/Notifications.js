.pragma library

// Pure notification scheduling helpers. main.qml turns the returned events into
// native KNotifications; keeping detection here makes it unit-testable.

var PRAYER_IDS = ["fajr", "dhuhr", "asr", "maghrib", "isha"];

function crosses(previousMs, nowMs, targetMs) {
    return previousMs < targetMs && targetMs <= nowMs;
}

// events: { kind: "at"|"pre", id, time, dateKey, isTomorrow, isFriday, preMinutes? }
function dueEvents(nowMs, previousMs, state, options) {
    options = options || {};
    if (!options.enabled || !state || !state.isValid || !state.today || !state.tomorrow) {
        return [];
    }
    if (!isFinite(nowMs) || !isFinite(previousMs) || previousMs >= nowMs) {
        return [];
    }
    var preMinutes = Math.max(0, Math.round(Number(options.preMinutes) || 0));
    var atTime = options.atTime !== false;
    var events = [];

    var candidates = [];
    for (var i = 0; i < PRAYER_IDS.length; i++) {
        var id = PRAYER_IDS[i];
        candidates.push({
            id: id,
            time: state.today[id],
            dateKey: state.dateKey,
            isTomorrow: false,
            isFriday: !!state.isFriday
        });
    }
    candidates.push({
        id: "fajr",
        time: state.tomorrow.fajr,
        dateKey: state.tomorrowDateKey,
        isTomorrow: true,
        isFriday: false
    });

    for (var c = 0; c < candidates.length; c++) {
        var item = candidates[c];
        if (typeof item.time !== "number" || !isFinite(item.time)) {
            continue;
        }
        if (atTime && crosses(previousMs, nowMs, item.time)) {
            events.push({
                kind: "at",
                id: item.id,
                time: item.time,
                dateKey: item.dateKey,
                isTomorrow: item.isTomorrow,
                isFriday: item.isFriday
            });
        }
        if (preMinutes > 0) {
            var preTime = item.time - preMinutes * 60000;
            // Do not send a late "upcoming" reminder if the prayer already began.
            if (item.time > nowMs && crosses(previousMs, nowMs, preTime)) {
                events.push({
                    kind: "pre",
                    id: item.id,
                    time: item.time,
                    dateKey: item.dateKey,
                    isTomorrow: item.isTomorrow,
                    isFriday: item.isFriday,
                    preMinutes: preMinutes
                });
            }
        }
    }
    return events;
}

// Which athan file to play for the due events, or "". Waking the computer long
// after a prayer began must not start an athan.
function athanFor(events, nowMs, options) {
    if (!options || !options.enabled) {
        return "";
    }
    for (var i = events.length - 1; i >= 0; i--) {
        var event = events[i];
        if (event.kind !== "at" || nowMs - event.time > 120000 || options.prayers.indexOf(event.id) < 0) {
            continue;
        }
        return event.id === "fajr" && options.fajrFile ? options.fajrFile : options.file || "";
    }
    return "";
}

function eventKey(event) {
    if (!event) {
        return "";
    }
    return event.kind + ":" + event.id + ":" + event.dateKey + ":" + (event.kind === "pre" ? event.preMinutes : "at");
}
