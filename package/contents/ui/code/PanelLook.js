.pragma library
.import "SunCurve.js" as SunCurve
.import "Sky.js" as Sky
.import "ThemePresets.js" as ThemePresets

// The colors of the card in the panel for any moment of the day. Text colors
// are adjusted until they read well on both ends of the card's gradient.

function luminance(hex) {
    var c = Sky.rgb(hex).map(function (v) {
        v /= 255;
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
function contrast(a, b) {
    var x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}
function worst(color, grounds) {
    return Math.min.apply(null, grounds.map(function (g) { return contrast(color, g); }));
}
// Moves a color toward the text color until it can be read.
function readable(color, grounds, text) {
    for (var t = 0; t < 1; t += 0.1) {
        var c = Sky.mix(color, text, t);
        if (worst(c, grounds) >= 4.6) {
            return c;
        }
    }
    return text;
}

// themeId "" = the system's colors, given in `system` { background, text, accent }.
function make(themeId, state, ms, system) {
    var curve = state && state.isValid ? SunCurve.make(state.today) : null;
    var f = curve ? SunCurve.fraction(curve, ms) : 0.5;
    var height = curve ? SunCurve.altitude(curve, f) / curve.top : 1; // 1 at noon, 0 on the horizon
    var day = Math.max(0, Math.min(1, (height + 0.18) / 0.4));
    var low = Math.max(0, 1 - Math.abs(height) / 0.35);
    var next = state && state.isValid ? state.next.id : "fajr";
    var sky = curve ? Sky.at(curve, state.today, ms, state.hijri ? state.hijri.day : 1) : null;

    var theme = themeId ? ThemePresets.get(themeId) : null;
    var text = theme ? theme.text : system.text;
    var muted = theme ? theme.muted : Sky.mix(system.text, system.background, 0.3);
    var accent = theme ? theme.accent : system.accent;
    var grounds = theme ? [theme.gradientTop, theme.gradientBottom] : [system.background, system.background];
    var art = "";

    switch (theme ? theme.scene || "" : "system") {
    case "system":
        if (sky) {
            grounds = [Sky.mix(system.background, sky.accent, 0.2), Sky.mix(system.background, sky.sky[1], 0.1)];
        }
        break;
    case "sahar":
        var clay = Sky.mix(Sky.mix("#CDBBAA", "#EBCFAA", day), "#EDB68C", low * 0.6);
        grounds = [clay, Sky.mix(clay, "#FFF3E0", 0.35)];
        art = "wall";
        break;
    case "fajr":
        grounds = ThemePresets.dawn(next);
        break;
    case "layl":
        grounds = [Sky.mix("#0B1026", "#1D2A66", day), Sky.mix("#141D4C", "#2C3C86", day)];
        art = "moon";
        break;
    case "ufuq":
        if (sky) {
            grounds = [sky.sky[0], sky.sky[1]];
            accent = sky.accent;
        }
        text = "#FFFFFF";
        muted = "#C9D3E6";
        art = "horizon";
        break;
    case "khatt":
        grounds = [theme.card, "#143A33"];
        art = "line";
        break;
    case "zellij":
        var glaze = ThemePresets.glaze(next);
        grounds = [glaze.tile, Sky.mix(glaze.tile, "#FFFFFF", 0.22)];
        text = glaze.ink;
        muted = Sky.mix(glaze.ink, glaze.tile, 0.25);
        accent = glaze.ink;
        art = "rosette";
        break;
    case "sadu":
        grounds = [Sky.mix("#4A0F14", "#7A1B20", day), Sky.mix("#5E1318", "#8E2328", day)];
        art = "weave";
        break;
    }
    accent = readable(accent, grounds, text);
    return {
        grounds: grounds, text: text, muted: readable(muted, grounds, text), accent: accent,
        track: Sky.mix(grounds[0], text, 0.22),
        accentInk: contrast(accent, "#FFFFFF") >= contrast(accent, "#14110D") ? "#FFFFFF" : "#14110D",
        art: art
    };
}
