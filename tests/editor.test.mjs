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
const Edit = loadQmlJs(code("LayoutEdit.js"));
const Duas = loadQmlJs(code("Duas.js"));
const Notifications = loadQmlJs(code("Notifications.js"));
const Registry = loadQmlJs(code("ElementRegistry.js"));
const Presets = loadQmlJs(code("Presets.js"), { Registry });
const LayoutModel = loadQmlJs(code("LayoutModel.js"), { Registry, Presets });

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
    Edit.moveRow(s, 1, 0);
    assert.equal(show(s), "c|abb");
    Edit.remove(s, 0, 0);
    assert.equal(show(s), "abb");
    const empty = surface();
    same(Edit.insert(empty, { type: "x" }, { row: 0, index: 0 }), { row: 0, index: 0 });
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

test("Settings: every text has an Arabic translation with the same placeholders", () => {
    const L10n = { resolveLanguage: (m) => m };
    const Text = loadQmlJs(code("SettingsText.js"), { L10n });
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
    const missing = [...used].filter(t => Text.AR[t] === undefined);
    assert.deepEqual(missing, []);
    for (const t of used) assert.equal(holes(Text.AR[t]), holes(t), t);
    const unused = Object.keys(Text.AR).filter(t => !used.has(t));
    assert.deepEqual(unused, []);
    assert.equal(Text.translate("en", "Layout"), "Layout");
    assert.equal(Text.languageFor("widget", "ar", []), "ar");
    assert.equal(Text.languageFor("en", "ar", []), "en");
});
