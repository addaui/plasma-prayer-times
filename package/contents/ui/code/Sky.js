.pragma library
.import "SunCurve.js" as SunCurve

// The Ufuq sky at any moment: colors, stars, lamps, and where the sun and moon
// stand. Everything comes from the timetable and the Hijri day; no ephemeris.

var LUNAR_MONTH = 29.53;
// Accent text (the highlighted row) is always drawn in this ink.
var INK = "#17121F";

// Keyed by sun height: 1 = solar noon, 0 = on the horizon, -1 = Fajr or Isha.
// sky: top to horizon. White text sits on the first two, so keep those dark.
var NIGHT = { h: -1, sky: ["#080D22", "#101A3C", "#1D2C58", "#33467A"], far: "#24315E", mid: "#1A2448", accent: "#B4C2FA", stars: 1, lamps: 1 };
var NOON = { h: 0.7, sky: ["#0F3A5F", "#1F5F86", "#4C93AE", "#A9CFCB"], far: "#2F6F86", mid: "#1D4C61", accent: "#9ADBE0", stars: 0, lamps: 0 };
var MORNING = [
    NIGHT,
    { h: -0.5, sky: ["#0E1B40", "#2C3A74", "#8A6596", "#E0A0A0"], far: "#4C4676", mid: "#2A2C55", accent: "#EDB4B8", stars: 0.45, lamps: 0.9 },
    { h: 0, sky: ["#25407A", "#5D5F9C", "#DE9AA0", "#FFD3A6"], far: "#80648A", mid: "#463F68", accent: "#FFC9A6", stars: 0, lamps: 0.2 },
    { h: 0.25, sky: ["#17507C", "#2F6F96", "#8FBCC4", "#F3DDB4"], far: "#4F7F95", mid: "#2B5468", accent: "#F3D9A8", stars: 0, lamps: 0 },
    NOON
];
var EVENING = [
    NIGHT,
    { h: -0.5, sky: ["#12183C", "#33285E", "#8A3F68", "#D0705A"], far: "#4A2C56", mid: "#2A1E40", accent: "#F2957A", stars: 0.45, lamps: 1 },
    { h: 0, sky: ["#1C2350", "#5A3B72", "#C8604F", "#F6A85C"], far: "#7A3F5C", mid: "#43274A", accent: "#F6A85C", stars: 0, lamps: 0.75 },
    { h: 0.25, sky: ["#1F4470", "#4B6A93", "#C79A7E", "#F7CE90"], far: "#7B6072", mid: "#463C55", accent: "#F7CE90", stars: 0, lamps: 0 },
    NOON
];

function rgb(hex) {
    return [1, 3, 5].map(function (i) { return parseInt(hex.substr(i, 2), 16); });
}

function mix(a, b, t) {
    var x = rgb(a);
    var y = rgb(b);
    return "#" + [0, 1, 2].map(function (i) {
        var v = Math.round(x[i] + (y[i] - x[i]) * t).toString(16);
        return v.length < 2 ? "0" + v : v;
    }).join("");
}

function blend(frames, h) {
    if (h <= frames[0].h) {
        return frames[0];
    }
    for (var i = 1; i < frames.length; i++) {
        var a = frames[i - 1];
        var b = frames[i];
        if (h <= b.h) {
            var t = (h - a.h) / (b.h - a.h);
            return {
                sky: a.sky.map(function (c, k) { return mix(c, b.sky[k], t); }),
                far: mix(a.far, b.far, t),
                mid: mix(a.mid, b.mid, t),
                accent: mix(a.accent, b.accent, t),
                stars: a.stars + (b.stars - a.stars) * t,
                lamps: a.lamps + (b.lamps - a.lamps) * t
            };
        }
    }
    return frames[frames.length - 1];
}

// 0 = new, 0.5 = full. The Hijri day is close enough for a drawing.
function moonPhase(hijriDay) {
    return Math.max(0, Math.min(1, (Number(hijriDay || 1) - 0.5) / LUNAR_MONTH));
}

// Where a body at curve position f stands: x runs 0..1 from rising to setting,
// y is 0 on the horizon and 1 at its highest.
function place(curve, f) {
    var half = Math.acos(curve.horizon) / (2 * Math.PI);
    return { x: (f - 0.5 + half) / (2 * half), y: SunCurve.altitude(curve, f) / curve.top };
}

function at(curve, times, ms, hijriDay) {
    var f = SunCurve.fraction(curve, ms);
    var sun = place(curve, f);
    var morning = f < 0.5;
    var h = sun.y;
    if (h < 0) {
        var edge = SunCurve.altitude(curve, SunCurve.fraction(curve, morning ? times.fajr : times.isha)) / curve.top;
        h = edge < 0 ? Math.max(-1, -h / edge) : -1;
    }
    var frame = blend(morning ? MORNING : EVENING, h);
    var phase = moonPhase(hijriDay);
    // The moon trails the sun by its phase: opposite it when full.
    var mf = f - phase;
    var moon = place(curve, mf - Math.floor(mf));
    return {
        sky: frame.sky, far: frame.far, mid: frame.mid, accent: frame.accent,
        stars: frame.stars, lamps: frame.lamps,
        sun: sun,
        moon: { x: moon.x, y: moon.y, phase: phase, visible: moon.y > 0 && h < 0 }
    };
}

// The lit part of the moon, from new (0) through full (0.5) and back.
function drawMoon(ctx, x, y, r, phase) {
    ctx.fillStyle = "rgba(180,196,245,0.16)";
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();
    var side = phase <= 0.5 ? 1 : -1;
    var terminator = Math.cos(phase * 2 * Math.PI) * r * side;
    ctx.beginPath();
    for (var i = 0; i <= 48; i++) {
        var a = i <= 24 ? -Math.PI / 2 + Math.PI * i / 24 : Math.PI / 2 - Math.PI * (i - 24) / 24;
        var px = Math.cos(a) * (i <= 24 ? r * side : terminator);
        if (i === 0) {
            ctx.moveTo(x + px, y + Math.sin(a) * r);
        } else {
            ctx.lineTo(x + px, y + Math.sin(a) * r);
        }
    }
    ctx.closePath();
    ctx.fillStyle = "#EEF1FF";
    ctx.fill();
}
