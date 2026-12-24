import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const SunCurve = loadQmlJs(resolve(base, "SunCurve.js"));
const Sky = loadQmlJs(resolve(base, "Sky.js"), { SunCurve });
const at = (h, m) => new Date(2026, 11, 23, h, m).getTime();
const times = { fajr: at(5, 33), sunrise: at(6, 55), maghrib: at(17, 45), isha: at(19, 15) };
const curve = SunCurve.make(times);
const view = (h, m, day = 14) => Sky.at(curve, times, at(h, m), day);
const luminance = hex => {
    const c = Sky.rgb(hex).map(v => v / 255).map(v => v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
};
const contrast = (a, b) => {
    const [x, y] = [luminance(a), luminance(b)];
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
};

test("the sun rises and sets on the horizon and peaks between", () => {
    const rise = view(6, 55).sun, set = view(17, 45).sun, noon = view(12, 20).sun;
    assert.ok(Math.abs(rise.x) < 0.01 && Math.abs(rise.y) < 0.01);
    assert.ok(Math.abs(set.x - 1) < 0.01 && Math.abs(set.y) < 0.01);
    assert.ok(Math.abs(noon.x - 0.5) < 0.01 && noon.y > 0.99);
});

test("stars and lamps follow the timetable", () => {
    assert.equal(view(12, 20).stars, 0);
    assert.equal(view(12, 20).lamps, 0);
    assert.ok(view(17, 45).lamps > 0.5, "lamps are lit at Maghrib");
    for (const [h, m] of [[19, 15], [23, 0], [3, 0], [5, 33]]) {
        assert.ok(view(h, m).stars > 0.98 && view(h, m).lamps > 0.98, `${h}:${m} is night`);
    }
});

test("the moon follows its Hijri phase", () => {
    assert.ok(view(23, 0, 14).moon.visible, "a full moon is up all night");
    assert.ok(view(3, 0, 14).moon.visible);
    assert.ok(!view(23, 0, 2).moon.visible, "a young crescent has already set");
    assert.ok(view(4, 0, 25).moon.visible, "a waning crescent rises before dawn");
    assert.ok(!view(21, 0, 25).moon.visible);
    assert.ok(!view(12, 0, 14).moon.visible, "no moon by day");
    assert.ok(Math.abs(Sky.moonPhase(15) - 0.5) < 0.02);
});

test("text on the sky and on the highlighted row is readable every minute", () => {
    for (let min = 0; min < 1440; min += 5) {
        const v = view(0, min);
        for (const color of v.sky.slice(0, 2)) {
            assert.ok(contrast("#FFFFFF", color) >= 4.5, `minute ${min}: ${color}`);
        }
        assert.ok(contrast(Sky.INK, v.accent) >= 7, `minute ${min}: accent ${v.accent}`);
    }
});
