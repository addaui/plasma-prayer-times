.pragma library

// The sun's path over 24 hours, derived from the timetable alone.
//
// Solar altitude follows cos(hour angle), so subtracting its value at sunset
// gives a curve that is exactly 0 at sunrise and maghrib, highest at solar
// noon, and negative at night. The window is solar noon +/- 12 hours.

var DAY_MS = 24 * 3600000;

function make(times) {
    if (!times || !(times.maghrib > times.sunrise)) {
        return null;
    }
    var noon = (times.sunrise + times.maghrib) / 2;
    var halfDay = Math.min(0.98, (times.maghrib - times.sunrise) / DAY_MS) * Math.PI;
    var horizon = Math.cos(halfDay);
    return { noon: noon, horizon: horizon, top: 1 - horizon, bottom: -1 - horizon };
}

// Position across the window, 0..1. Times outside it wrap to the same clock time.
function fraction(curve, ms) {
    var f = (ms - curve.noon) / DAY_MS + 0.5;
    return f - Math.floor(f);
}

// Height above (+) or below (-) the horizon at a window position.
function altitude(curve, f) {
    return Math.cos((f - 0.5) * 2 * Math.PI) - curve.horizon;
}
