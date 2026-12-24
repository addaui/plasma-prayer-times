process.env.TZ = "Asia/Riyadh";

import test from "node:test";
import assert from "node:assert";
import { readFileSync, readdirSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const ui = resolve(root, "package/contents/ui");
const code = name => resolve(ui, "code", name);
const Bands = loadQmlJs(code("Bands.js"));
const Edit = loadQmlJs(code("LayoutEdit.js"), { Bands });
const Duas = loadQmlJs(code("Duas.js"));
const Notifications = loadQmlJs(code("Notifications.js"));
const Registry = loadQmlJs(code("ElementRegistry.js"));
const Presets = loadQmlJs(code("Presets.js"), { Registry });
const LayoutModel = loadQmlJs(code("LayoutModel.js"), { Registry, Presets, Bands });

const surface = (...rows) => ({ sections: rows.map(items => ({ align: "end", items: items.split("").map(type => ({ type })) })) });
const show = s => s.sections.map(r => r.items.map(i => i.type).join("")).join("|");
const same = (a, b) => assert.deepEqual(JSON.parse(JSON.stringify(a)), b);

test("LayoutEdit: moving blocks inside, between and into new rows", () => {
    let s = surface("abc", "d");
    same(Edit.move(s, 0, 0, { row: 0, index: 3 }), { row: 0, index: 2 });
    assert.equal(show(s), "bca|d");
    same(Edit.move(s, 0, 2, { row: 0, index: 0 }), { row: 0, index: 0 });
    assert.equal(show(s), "abc|d");
    same(Edit.move(s, 0, 1, { row: 0, index: 1 }), { row: 0, index: 1 });
    assert.equal(show(s), "abc|d", "dropping in place changes nothing");
    same(Edit.move(s, 0, 1, { row: 1, index: 0 }), { row: 1, index: 0 });
    assert.equal(show(s), "ac|bd");
    same(Edit.move(s, 0, 0, { row: 2, newRow: true, align: "start" }), { row: 2, index: 0 });
    assert.equal(show(s), "c|bd|a");
    assert.equal(s.sections[2].align, "start");
    same(Edit.move(s, 0, 0, { row: 1, index: 2 }), { row: 0, index: 2 });
    assert.equal(show(s), "bdc|a", "an emptied row disappears and the target follows");
    same(Edit.move(s, 1, 0, { row: 0, newRow: true }), { row: 0, index: 0 });
    assert.equal(show(s), "a|bdc");
    assert.equal(Edit.move(s, 5, 0, { row: 0 }), null);
});

test("LayoutEdit: insert, remove, duplicate and row order", () => {
    const s = surface("a");
    same(Edit.insert(s, { type: "b" }, { row: 0 }), { row: 0, index: 1 });
    same(Edit.duplicate(s, 0, 1), { row: 0, index: 2 });
    assert.notEqual(s.sections[0].items[1], s.sections[0].items[2]);
    Edit.insert(s, { type: "c" }, { row: 9, newRow: true });
    assert.equal(show(s), "abb|c");
    assert.equal(Edit.moveRow(s, 1, -1), 0);
    assert.equal(show(s), "c|abb");
    Edit.remove(s, 0, 0);
    assert.equal(show(s), "abb");
    const empty = surface();
    same(Edit.insert(empty, { type: "x" }, { row: 0, index: 0 }), { row: 0, index: 0 });
});

// "ab / c + d" = rows ab and c in one column, d in the column beside them.
const shape = s => Bands.group(Bands.tidy(s.sections)).map(b => b.columns.map(c => c.map(r => s.sections[r].items.map(i => i.type).join("")).join(" / ")).join(" + ")).join(" | ");

test("Columns: a block beside two rows, and back", () => {
    let s = surface("ab", "c", "d");
    same(Edit.move(s, 2, 0, { beside: 0, col: 1 }), { row: 1, index: 0 });
    assert.equal(shape(s), "ab + d | c");
    // c joins the first column, under ab
    assert.equal(Edit.moveRowTo(s, 2, { row: 1, newRow: true, band: s.sections[0].band, col: 0 }), 1);
    assert.equal(shape(s), "ab / c + d");
    same(Edit.insert(s, { type: "e" }, { beside: 2, col: 0 }), { row: 0, index: 0 });
    assert.equal(shape(s), "e + ab / c + d");
    Edit.insert(s, { type: "f" }, { beside: 0, col: 2 });
    assert.equal(shape(s), "e + ab / c + f + d");
    Edit.remove(s, 0, 0);
    Edit.remove(s, 2, 0);
    assert.equal(shape(s), "ab / c + d");
    Edit.insert(s, { type: "z" }, { row: 9, newRow: true });
    Edit.insert(s, { type: "y" }, { beside: 3, col: 1 });
    assert.equal(shape(s), "ab / c + d | z + y");
    Edit.move(s, 3, 0, { row: 0, newRow: true });
    assert.equal(shape(s), "z | ab / c + d | y", "bands that touch never merge");
    Edit.remove(s, 3, 0);
    assert.equal(shape(s), "z | ab | c | y", "one column is no band");
    assert.ok(s.sections.every(r => r.band === undefined && r.col === undefined));
});

test("Columns: stepping a row up and down, and the beside button", () => {
    let s = surface("a", "b", "c", "d");
    assert.equal(Edit.moveBeside(s, 1), 1);
    assert.equal(shape(s), "a + b | c | d");
    assert.equal(Edit.moveRow(s, 2, -1), 0);
    assert.equal(shape(s), "c | a + b | d", "past the whole band");
    assert.equal(Edit.moveRow(s, 0, 1), 2);
    assert.equal(shape(s), "a + b | c | d");
    Edit.moveRow(s, 1, 1);
    assert.equal(shape(s), "a | b | c | d", "out of the band first");
    assert.equal(Edit.moveRow(s, 0, -1), 0);
    assert.equal(Edit.moveBeside(s, 0), 1);
    assert.equal(shape(s), "b + a | c | d");
});

test("Columns: settings survive saving; column settings stay with the column", () => {
    const item = { type: "next.name", style: { align: "center", width: 120 } };
    const full = LayoutModel.load(JSON.stringify({ surfaces: { full: { sections: [
        { band: 7, col: 3, items: [item] }, { band: 7, col: 3, colWidth: 90, colAlign: "end", items: [item] },
        { band: 7, col: 5, colGap: 20, items: [item] }, { band: 9, col: 0, colWidth: 50, items: [item] }
    ] } } })).surfaces.full.sections;
    same(full.map(s => [s.band, s.col, s.colWidth, s.colAlign, s.colGap]).map(r => r.map(v => v ?? null)),
        [[1, 0, 90, "end", null], [1, 0, null, null, null], [1, 1, null, null, 20], [null, null, null, null, null]]);
    same(full[0].items[0].style, { width: 120, align: "center" });
    const undo = LayoutModel.defaults();
    assert.equal(LayoutModel.presetForSurface(LayoutModel.applyPreset(undo, "panelHorizontal", "sideBySide"), "panelHorizontal"), "sideBySide");
});

test("Panel card: text reads well for every theme at every time of day", () => {
    const SunCurve = loadQmlJs(code("SunCurve.js"));
    const Sky = loadQmlJs(code("Sky.js"), { SunCurve });
    const ThemePresets = loadQmlJs(code("ThemePresets.js"));
    const Look = loadQmlJs(code("PanelLook.js"), { SunCurve, Sky, ThemePresets });
    const HijriData = loadQmlJs(code("HijriData.js"));
    const Hijri = loadQmlJs(code("Hijri.js"), { HijriData });
    const PE = loadQmlJs(code("PrayerEngine.js"), { Adhan: loadQmlJs(code("Adhan.js")), Hijri });
    const cfg = { latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0 };
    const systems = [{ background: "#eff0f1", text: "#232629", accent: "#3daee9" }, { background: "#202326", text: "#fcfcfc", accent: "#3daee9" }];
    const themes = [...ThemePresets.list().map(t => [t.id, systems[0]]), ["", systems[0]], ["", systems[1]]];
    for (const [id, system] of themes) {
        const seen = new Set();
        for (let min = 0; min < 1440; min += 15) {
            const ms = new Date(2026, 11, 24, 0, min).getTime();
            const look = Look.make(id, PE.computeState(ms, cfg), ms, system);
            for (const key of ["text", "muted", "accent"]) {
                const c = Look.worst(look[key], look.grounds);
                assert.ok(c >= 4.5, `${id || "system"} ${key} ${c.toFixed(2)} at ${min}`);
            }
            seen.add(look.grounds.join());
        }
        if (id !== "khatt") assert.ok(seen.size > 3, `${id} follows the day`);
    }
    assert.ok(Look.make("ufuq", null, 0, systems[0]).text, "works before the first calculation");
});

test("LayoutEdit: undo and redo, with one step per slider drag", () => {
    const h = new Edit.History(3);
    h.record("1", "size", 0);
    h.record("2", "size", 500);
    h.record("3", "size", 3000);
    assert.equal(h.undo("4"), "3");
    assert.equal(h.undo("3"), "1");
    assert.equal(h.undo("1"), null);
    assert.equal(h.redo("1"), "3");
    h.record("3", "", 4000);
    assert.equal(h.redo("x"), null, "a new change drops the redo steps");
    for (let i = 0; i < 9; i++) h.record(String(i), "", i);
    assert.equal(h.past.length, 3);
});

test("LayoutModel: exact values survive, bad ones are dropped, named ones still load", () => {
    const raw = { version: 1, surfaces: { full: { spacing: 13, padding: 9999, sections: [
        { gap: 7, before: 5, items: [{ type: "next.name", props: { size: 33 }, style: { before: -4, shift: 2, opacity: 1, weight: "x", color: "#12ab34" } }] },
        { gap: "m", items: [{ type: "next.time", props: { size: "l" }, style: { color: "url(x)" } }] }
    ] } } };
    const full = LayoutModel.load(JSON.stringify(raw)).surfaces.full;
    assert.equal(full.spacing, 13);
    assert.ok(full.padding === undefined || full.padding <= 200);
    assert.equal(full.sections[0].gap, 7);
    assert.equal(full.sections[0].before, 5);
    assert.equal(full.sections[0].items[0].props.size, 33);
    same(full.sections[0].items[0].style, { before: -4, shift: 2, color: "#12ab34" });
    assert.equal(full.sections[1].gap, "m");
    assert.equal(full.sections[1].items[0].props.size, "l");
    assert.equal(full.sections[1].items[0].style, undefined);
    const once = LayoutModel.serialize(LayoutModel.load(JSON.stringify(raw)));
    assert.equal(LayoutModel.serialize(LayoutModel.load(once)), once);
});

test("Duas: complete, sourced, and spread over the chosen hours without repeats", () => {
    assert.equal(Duas.LIST.length, 24);
    assert.equal(new Set(Duas.LIST.map(d => d.ar)).size, 24);
    for (const d of [...Duas.LIST, Duas.AFTER_ATHAN]) {
        for (const key of ["ar", "en", "sourceAr", "sourceEn"]) assert.ok(d[key].trim().length > 2, key);
    }
    for (let day = 1; day <= 28; day++) {
        const noon = new Date(2027, 1, day, 12).getTime();
        const list = Duas.scheduleFor(noon, 5, 8, 22);
        assert.equal(new Set(list.map(e => e.dua.ar)).size, 5);
        list.forEach((e, i) => {
            const hour = new Date(e.time).getHours();
            assert.ok(hour >= 8 && hour < 22);
            assert.ok(i === 0 || e.time > list[i - 1].time);
        });
        // Ticking through the day shows each exactly once.
        let shown = 0;
        const start = new Date(2027, 1, day).getTime();
        for (let t = start; t < start + 86400000; t += 30000) {
            if (Duas.due(t + 30000, t, { enabled: true, count: 5, from: 8, to: 22 })) shown++;
        }
        assert.equal(shown, 5);
    }
    const first = Duas.scheduleFor(new Date(2027, 1, 1).getTime(), 1, 8, 22)[0].time;
    const on = { enabled: true, count: 1, from: 8, to: 22 };
    assert.ok(Duas.due(first + 60000, first - 1, on));
    assert.equal(Duas.due(first + 3600000, first - 1, on), null, "not after a long sleep");
    assert.equal(Duas.due(first + 60000, first - 1, { ...on, enabled: false }), null);
    same(Duas.scheduleFor(first, 3, 22, 8), []);
});

test("Athan: only for chosen prayers that just began", () => {
    const now = 1e12;
    const at = (id, ago) => [{ kind: "at", id, time: now - ago }];
    const o = { enabled: true, prayers: ["fajr", "asr"], file: "a.ogg", fajrFile: "" };
    assert.equal(Notifications.athanFor(at("asr", 1000), now, o), "a.ogg");
    assert.equal(Notifications.athanFor(at("fajr", 0), now, o), "a.ogg");
    assert.equal(Notifications.athanFor(at("fajr", 0), now, { ...o, fajrFile: "f.ogg" }), "f.ogg");
    assert.equal(Notifications.athanFor(at("dhuhr", 0), now, o), "");
    assert.equal(Notifications.athanFor(at("asr", 600000), now, o), "", "the computer slept");
    assert.equal(Notifications.athanFor([{ kind: "pre", id: "asr", time: now }], now, o), "");
    assert.equal(Notifications.athanFor(at("asr", 0), now, { ...o, enabled: false }), "");
    assert.equal(Notifications.athanFor(at("asr", 0), now, { ...o, file: "" }), "");
});

test("Settings: every text is translated into every language with the same placeholders", () => {
    const Text = loadQmlJs(code("SettingsText.js"));
    const files = readdirSync(resolve(ui, "config")).filter(f => f.endsWith(".qml")).map(f => resolve(ui, "config", f));
    const used = new Set();
    for (const f of files) {
        const src = readFileSync(f, "utf8");
        for (const m of src.matchAll(/\btr\(("(?:[^"\\]|\\.)*")/g)) used.add(JSON.parse(m[1]));
        for (const m of src.matchAll(/\{ key: "\w+", label: ("[^"]+")/g)) used.add(JSON.parse(m[1]));
        // Conditional texts: tr(x ? "a" : "b") would escape this check.
        assert.ok(!/\btr\([^"()]*\?\s*"/.test(src), f);
    }
    for (const m of readFileSync(resolve(root, "package/contents/config/config.qml"), "utf8").matchAll(/translate\(model\.lang, ("[^"]*")/g)) used.add(JSON.parse(m[1]));
    assert.ok(used.size > 80);
    const holes = s => (s.match(/\{\w+\}/g) || []).sort().join();
    assert.equal(Object.keys(Text.TABLES).length, 9);
    for (const [lang, table] of Object.entries(Text.TABLES)) {
        assert.deepEqual([...used].filter(t => !table[t]), [], `missing in ${lang}`);
        assert.deepEqual(Object.keys(table).filter(t => !used.has(t)), [], `unused in ${lang}`);
        for (const t of used) assert.equal(holes(table[t]), holes(t), `${lang}: ${t}`);
    }
    assert.equal(Text.translate("en", "Layout"), "Layout");
    assert.equal(Text.languageFor("widget", "ar", []), "ar");
    assert.equal(Text.languageFor("en", "ar", []), "en");
    assert.equal(Text.languageFor("ur", "ar", []), "ur");
});

test("Duas in a taskbar: those that fit, then smaller letters, then the shortest", () => {
    const D = loadQmlJs(code("Duas.js"));
    assert.deepEqual([...D.fitting([100, 90, 80, 70, 60, 50, 400], 100)], [0, 1, 2, 3, 4, 5]);
    assert.deepEqual([...D.fitting([100, 110, 400], 100)], [0, 1]);
    assert.deepEqual([...D.fitting([300, 200, 400], 50)], [1]);
    for (let hour = 0; hour < 24; hour++) {
        const dua = D.forHour(new Date(2026, 11, 24, hour).getTime(), [6, 8]);
        assert.ok(dua === D.LIST[6] || dua === D.LIST[8]);
    }
});
