import test from "node:test";
import assert from "node:assert";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const base = resolve(dirname(fileURLToPath(import.meta.url)), "../package/contents/ui/code");
const C = loadQmlJs(resolve(base, "CityPresets.js"));

test("city presets have valid coordinates, unique ids, and both names", () => {
    const cities = C.all();
    assert.ok(cities.length >= 45, "a useful worldwide set");
    const ids = new Set();
    for (const city of cities) {
        assert.ok(!ids.has(city.id), `duplicate ${city.id}`);
        ids.add(city.id);
        assert.ok(city.en.length > 0 && city.ar.length > 0 && city.countryEn.length > 0 && city.countryAr.length > 0, city.id);
        assert.ok(city.lat >= -90 && city.lat <= 90, `${city.id} lat`);
        assert.ok(city.lon >= -180 && city.lon <= 180, `${city.id} lon`);
    }
    assert.equal(new Set(cities.map(c => c.id)).size, cities.length);
});

test("find matches exact and nearby coordinates, not distant ones", () => {
    assert.equal(C.find(21.4225, 39.8262).id, "makkah");
    assert.equal(C.find(24.7136, 46.6753).id, "riyadh");
    assert.equal(C.find(-33.8688, 151.2093).id, "sydney");
    assert.equal(C.find(21.43, 39.83).id, "makkah", "nearby hand-edited coords still match");
    assert.equal(C.find(0, 0), null);
    assert.equal(C.find(10, 10), null);
    assert.equal(C.find("bad", 10), null);
    assert.equal(C.find(undefined, undefined), null);
});

test("localized names and labels", () => {
    const makkah = C.find(21.4225, 39.8262);
    assert.equal(C.name(makkah, "ar"), "مكة المكرمة");
    assert.equal(C.name(makkah, "en"), "Makkah");
    assert.equal(C.label(makkah, "ar"), "مكة المكرمة، السعودية");
    assert.equal(C.label(makkah, "en"), "Makkah, Saudi Arabia");
    assert.equal(C.name(null, "ar"), "");
    assert.equal(C.label(null, "en"), "");
});

test("City names in the other languages", () => {
    const makkah = C.CITIES.find(c => c.id === "makkah");
    assert.equal(C.label(makkah, "tr"), "Mekke, Suudi Arabistan");
    assert.equal(C.label(makkah, "zh"), "麦加，沙特阿拉伯");
    assert.equal(C.name(C.CITIES.find(c => c.id === "lagos"), "fr"), "Lagos");
    for (const lang of ["fa", "ur", "hi", "zh"]) {
        for (const c of C.CITIES) assert.ok(!/[a-z]/i.test(C.label(c, lang)), `${lang} ${c.id}`);
    }
});

test("Typed coordinates: any decimal mark and digits, never cut short", () => {
    for (const typed of ["48.8566", "48,8566", " +48.8566 ", "\u0664\u0668\u066b\u0668\u0665\u0666\u0666", "\u06f4\u06f8.\u06f8\u06f5\u06f6\u06f6"]) {
        assert.equal(C.parseCoordinate(typed, 90), 48.8566, typed);
    }
    assert.equal(C.parseCoordinate("\u221233.9", 90), -33.9);
    assert.equal(C.parseCoordinate("-180", 180), -180);
    for (const typed of ["", "abc", "95", "-90.1", "48.85.66", "48.8566, 2.3522", "1e1", "-", "48N"]) {
        assert.ok(Number.isNaN(C.parseCoordinate(typed, 90)), typed);
    }
});
