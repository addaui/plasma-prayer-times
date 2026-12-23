.pragma library
.import "HijriData.js" as HijriData

var DAY_MS = 86400000;
var _starts = null;

function _ensureStarts() {
    if (_starts !== null) {
        return;
    }
    var s = [HijriData.EPOCH_DAY];
    var acc = HijriData.EPOCH_DAY;
    for (var i = 0; i < HijriData.LENGTHS.length; i++) {
        acc += HijriData.LENGTHS[i];
        s.push(acc);
    }
    _starts = s;
}

// Days since 1970-01-01 for a local civil date (timezone independent).
function civilDayNumber(dateMs) {
    var d = new Date(dateMs);
    return Math.floor(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / DAY_MS);
}

function fromDayNumber(dayNumber) {
    _ensureStarts();
    var starts = _starts;
    var months = starts.length - 1;
    if (dayNumber < starts[0] || dayNumber >= starts[months]) {
        return null;
    }
    var lo = 0;
    var hi = months - 1;
    while (lo <= hi) {
        var mid = (lo + hi) >> 1;
        if (starts[mid] <= dayNumber) {
            lo = mid + 1;
        } else {
            hi = mid - 1;
        }
    }
    var idx = hi;
    var year = HijriData.START_YEAR + Math.floor(idx / 12);
    var month = (idx % 12) + 1;
    return { year: year, month: month, day: dayNumber - starts[idx] + 1 };
}

// offsetDays: positive values advance the displayed Hijri date by that many days.
function fromDate(dateMs, offsetDays) {
    if (typeof dateMs !== "number" || !isFinite(dateMs)) {
        return null;
    }
    var offset = (typeof offsetDays === "number" && isFinite(offsetDays)) ? Math.round(offsetDays) : 0;
    return fromDayNumber(civilDayNumber(dateMs) + offset);
}
