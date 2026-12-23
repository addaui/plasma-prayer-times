import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const Sun = loadQmlJs(resolve(base, "SunCurve.js"));
const at = (h, m) => new Date(2026, 11, 23, h, m).getTime();
const curve = Sun.make({ sunrise: at(6, 55), maghrib: at(17, 45) });
const alt = ms => Sun.altitude(curve, Sun.fraction(curve, ms));

test("sun curve crosses the horizon exactly at sunrise and maghrib", () => {
    assert.ok(Math.abs(alt(at(6, 55))) < 1e-9);
    assert.ok(Math.abs(alt(at(17, 45))) < 1e-9);
    assert.ok(alt(at(12, 20)) > alt(at(9, 0)) && alt(at(9, 0)) > 0);
    assert.ok(alt(at(5, 33)) < 0 && alt(at(19, 15)) < 0);
});

test("positions run in clock order and wrap after midnight", () => {
    assert.ok(Math.abs(Sun.fraction(curve, at(12, 20)) - 0.5) < 1e-9);
    assert.ok(Sun.fraction(curve, at(5, 33)) < Sun.fraction(curve, at(19, 15)));
    assert.ok(Math.abs(Sun.fraction(curve, at(3, 0)) - Sun.fraction(curve, at(3, 0) + Sun.DAY_MS)) < 1e-9);
});

test("unusable or extreme days are handled", () => {
    assert.equal(Sun.make(null), null);
    assert.equal(Sun.make({ sunrise: 10, maghrib: 10 }), null);
    const polar = Sun.make({ sunrise: at(0, 5), maghrib: at(23, 55) });
    assert.ok(polar.top > polar.bottom && Number.isFinite(polar.horizon));
});
