import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const SunCurve = loadQmlJs(resolve(base, "SunCurve.js"));
const Sky = loadQmlJs(resolve(base, "SkyLight.js"), { SunCurve });
const at = (h, m) => new Date(2026, 11, 23, h, m).getTime();
const times = { fajr: at(5, 33), sunrise: at(6, 55), maghrib: at(17, 45), isha: at(19, 15) };
const curve = SunCurve.make(times);
const light = (h, m, day) => Sky.at(curve, times, at(h, m), day);

test("the sun is the light by day and through both twilights", () => {
    for (const [h, m] of [[6, 10], [9, 0], [12, 20], [17, 30], [18, 20]]) {
        assert.equal(light(h, m, 14).source, "sun", `${h}:${m}`);
    }
    assert.deepEqual([...light(6, 10, 14).color], [...Sky.DAWN]);
    assert.deepEqual([...light(18, 20, 14).color], [...Sky.EMBER]);
    assert.ok(light(12, 20, 14).strength > light(17, 30, 14).strength);
});

test("the moon follows its Hijri phase", () => {
    assert.equal(light(23, 0, 14).source, "moon", "a full moon is up all night");
    assert.equal(light(3, 0, 14).source, "moon");
    assert.equal(light(23, 0, 2).source, "none", "a young crescent has already set");
    assert.equal(light(4, 0, 25).source, "moon", "a waning crescent rises before dawn");
    assert.equal(light(21, 0, 25).source, "none");
    assert.ok(Math.abs(Sky.moonPhase(15) - 0.5) < 0.02);
    assert.ok(light(23, 0, 14).strength > light(4, 0, 25).strength);
});

test("light values stay in range all day, all month", () => {
    for (let day = 1; day <= 30; day++) {
        for (let h = 0; h < 24; h++) {
            const l = light(h, 0, day);
            assert.ok(l.strength > 0 && l.strength <= 1 && l.f >= 0 && l.f < 1);
            assert.ok(l.color.every(c => c >= 0 && c <= 255));
        }
    }
});
