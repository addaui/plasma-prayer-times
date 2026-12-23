import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const Hijri = loadQmlJs(resolve(base, "Hijri.js"), {
    HijriData: loadQmlJs(resolve(base, "HijriData.js")),
});

const ts = (y, m, d, h = 12) => new Date(y, m - 1, d, h, 0, 0).getTime();

test("Umm al-Qura conversion matches known dates", () => {
    assert.deepEqual(Hijri.fromDate(ts(2026, 2, 18)), { year: 1447, month: 9, day: 1 });
    assert.deepEqual(Hijri.fromDate(ts(2026, 6, 16)), { year: 1448, month: 1, day: 1 });
    assert.deepEqual(Hijri.fromDate(ts(2026, 12, 23)), { year: 1448, month: 7, day: 14 });
    assert.deepEqual(Hijri.fromDate(ts(1937, 3, 14)), { year: 1356, month: 1, day: 1 });
});

test("offset advances or retards the displayed Hijri date", () => {
    assert.deepEqual(Hijri.fromDate(ts(2026, 12, 23), 1), { year: 1448, month: 7, day: 15 });
    assert.deepEqual(Hijri.fromDate(ts(2026, 12, 23), -2), { year: 1448, month: 7, day: 12 });
    assert.deepEqual(Hijri.fromDate(ts(2026, 6, 15)), { year: 1447, month: 12, day: 29 });
});

test("out-of-range and invalid inputs return null without throwing", () => {
    assert.equal(Hijri.fromDate(ts(1900, 1, 1)), null);
    assert.equal(Hijri.fromDate(ts(2100, 1, 1)), null);
    assert.equal(Hijri.fromDate(NaN), null);
    assert.equal(Hijri.fromDate(undefined), null);
    assert.equal(Hijri.fromDate(ts(2026, 12, 23), 99999), null);
    // Non-numeric offsets are ignored.
    assert.deepEqual(Hijri.fromDate(ts(2026, 12, 23), "x"), { year: 1448, month: 7, day: 14 });
});
