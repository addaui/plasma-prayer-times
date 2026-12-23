.pragma library
.import "SunCurve.js" as SunCurve

// Where the light comes from and what color it has, for the Rawshan theme.
// Everything is derived from the timetable and the Hijri day; no ephemeris.

var LUNAR_MONTH = 29.53;
var DAWN = [255, 143, 163];
var EMBER = [255, 122, 77];
var AFTERNOON = [255, 178, 98];
var NOON = [255, 208, 140];
var MOON = [168, 196, 255];

function mix(a, b, t) {
    var k = Math.max(0, Math.min(1, t));
    return [0, 1, 2].map(function (i) { return Math.round(a[i] + (b[i] - a[i]) * k); });
}

// 0 = new, 0.5 = full. The Hijri day is close enough for a drawing.
function moonPhase(hijriDay) {
    return Math.max(0, Math.min(1, (Number(hijriDay || 1) - 0.5) / LUNAR_MONTH));
}

// The moon trails the sun by its phase: opposite it when full.
function moonFraction(sunFraction, phase) {
    var f = sunFraction - phase;
    return f - Math.floor(f);
}

// { source: "sun" | "moon" | "none", f, color: [r, g, b], strength: 0..1 }
function at(curve, times, nowMs, hijriDay) {
    var f = SunCurve.fraction(curve, nowMs);
    var alt = SunCurve.altitude(curve, f);
    var morning = f < 0.5;
    if (alt >= 0) {
        var height = curve.top > 0 ? alt / curve.top : 0;
        var low = mix(morning ? DAWN : EMBER, AFTERNOON, height / 0.45);
        return { source: "sun", f: f, color: mix(low, NOON, (height - 0.45) / 0.55), strength: 0.8 + 0.2 * height };
    }
    // Twilight: from Fajr to sunrise and from Maghrib to Isha.
    var edge = SunCurve.altitude(curve, SunCurve.fraction(curve, morning ? times.fajr : times.isha));
    if (alt > edge && edge < 0) {
        return { source: "sun", f: f, color: morning ? DAWN : EMBER, strength: 0.3 + 0.5 * (1 - alt / edge) };
    }
    var phase = moonPhase(hijriDay);
    var mf = moonFraction(f, phase);
    if (SunCurve.altitude(curve, mf) > 0) {
        return { source: "moon", f: mf, color: MOON, strength: 0.3 + 0.45 * (1 - Math.cos(phase * 2 * Math.PI)) / 2 };
    }
    return { source: "none", f: f, color: MOON, strength: 0.18 };
}
