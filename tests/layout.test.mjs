process.env.TZ = "Asia/Riyadh";

import test from "node:test";
import assert from "node:assert";
import { existsSync, readFileSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { loadQmlJs } from "./helpers/loadQmlJs.mjs";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const base = resolve(root, "package/contents/ui/code");
const Registry = loadQmlJs(resolve(base, "ElementRegistry.js"));
const Presets = loadQmlJs(resolve(base, "Presets.js"), { Registry });
const Bands = loadQmlJs(resolve(base, "Bands.js"));
const LayoutModel = loadQmlJs(resolve(base, "LayoutModel.js"), { Registry, Presets, Bands });
const ThemePresets = loadQmlJs(resolve(base, "ThemePresets.js"));
const Ar = loadQmlJs(resolve(base, "L10nAr.js"));
const En = loadQmlJs(resolve(base, "L10nEn.js"));
const Adhan = loadQmlJs(resolve(base, "Adhan.js"));
const HijriData = loadQmlJs(resolve(base, "HijriData.js"));
const Hijri = loadQmlJs(resolve(base, "Hijri.js"), { HijriData });
const PE = loadQmlJs(resolve(base, "PrayerEngine.js"), { Adhan, Hijri });
const PreviewState = loadQmlJs(resolve(base, "PreviewState.js"), { PrayerEngine: PE });

const SURFACES = ["panelHorizontal", "panelVertical", "full"];
const INVALID = Symbol("invalid");

test("registry: 14 elements, existing components, complete manifests and translations", () => {
    const all = Registry.list();
    assert.equal(all.length, 14);
    assert.deepEqual(Registry.groups(), ["prayer", "time", "meta", "visual"]);
    const seen = new Set();
    for (const el of all) {
        assert.ok(!seen.has(el.type), `unique ${el.type}`);
        seen.add(el.type);
        assert.ok(existsSync(resolve(root, "package/contents/ui", Registry.componentFor(el.type))), `component for ${el.type}`);
        assert.ok(["prayer", "time", "meta", "visual"].includes(el.group), el.type);
        for (const cat of [Ar, En]) {
            assert.ok(cat.strings[el.labelKey], `${el.type} label in ${cat.id}`);
            assert.ok(cat.strings[`group.${el.group}`], `group ${el.group} in ${cat.id}`);
            for (const p of el.props) {
                assert.ok(cat.strings[p.labelKey], `${el.type}.${p.key} label in ${cat.id}`);
                assert.ok(["enum", "bool", "text", "size"].includes(p.type), `${el.type}.${p.key} type`);
                assert.ok(Object.prototype.hasOwnProperty.call(p, "default"), `${el.type}.${p.key} default`);
                if (p.type === "enum" || p.type === "size") {
                    assert.ok(Array.isArray(p.options) && p.options.length > 0, `${el.type}.${p.key} options`);
                    for (const opt of p.options) {
                        assert.ok(cat.strings[opt.labelKey], `option ${opt.labelKey} in ${cat.id}`);
                    }
                    assert.ok(p.options.some(o => o.value === p.default), `${el.type}.${p.key} default in options`);
                }
            }
        }
    }
    assert.equal(Registry.get("nope"), null);
    assert.equal(Registry.has("nope"), false);
    assert.equal(Registry.componentFor("nope"), "");
    assert.deepEqual(Registry.defaultProps("nope"), {});
    assert.equal(Registry.defaultProps("progress").variant, "line");
    assert.equal(Registry.propsFor("countdown").find(p => p.key === "format").default, "short");
});

test("presets: every item exists, every prop is valid, and all surfaces are present", () => {
    const names = Presets.list();
    assert.deepEqual(names, ["nextPrayer", "minimal", "allPrayers", "hero", "sideBySide"]);
    assert.deepEqual(Presets.list(), ["nextPrayer", "minimal", "allPrayers", "hero", "sideBySide"]);
    for (const name of names) {
        const surfaces = Presets.get(name);
        assert.deepEqual(Object.keys(surfaces).sort(), [...SURFACES].sort(), name);
        for (const surface of SURFACES) {
            const sections = surfaces[surface].sections;
            assert.ok(Array.isArray(sections) && sections.length > 0, `${name}.${surface} sections`);
            for (const section of sections) {
                assert.ok(["row", "column", "auto"].includes(section.direction));
                assert.ok(["start", "center", "end", "stretch"].includes(section.align));
                assert.ok(["xs", "s", "m", "l"].includes(section.gap));
                for (const item of section.items) {
                    const manifest = Registry.get(item.type);
                    assert.ok(manifest, `${name}.${surface}: unknown type ${item.type}`);
                    const propDefs = new Map(manifest.props.map(p => [p.key, p]));
                    for (const [key, value] of Object.entries(item.props)) {
                        const def = propDefs.get(key);
                        assert.ok(def, `${name}.${surface}: unknown prop ${item.type}.${key}`);
                        if (def.type === "enum" || def.type === "size") {
                            assert.ok(def.options.some(o => o.value === value), `${name}.${surface}: bad enum ${item.type}.${key}=${value}`);
                        } else if (def.type === "bool") {
                            assert.equal(typeof value, "boolean", `${name}.${surface}: ${item.type}.${key}`);
                        } else {
                            assert.equal(typeof value, "string", `${name}.${surface}: ${item.type}.${key}`);
                        }
                    }
                }
            }
        }
    }
    assert.deepEqual(Presets.get("missing").panelHorizontal, Presets.get("nextPrayer").panelHorizontal);
    // Returned presets are fresh copies.
    const first = Presets.get("nextPrayer");
    first.panelHorizontal.sections[0].items.length = 0;
    assert.ok(Presets.get("nextPrayer").panelHorizontal.sections[0].items.length > 0);
});

test("LayoutModel: defaults, normalization, unknown preservation, and presets", () => {
    const doc = LayoutModel.defaults();
    assert.equal(doc.version, 1);
    assert.deepEqual(Object.keys(doc.surfaces).sort(), [...SURFACES].sort());
    assert.equal(LayoutModel.presetForSurface(doc, "full"), "nextPrayer");
    assert.equal(LayoutModel.presetForSurface(doc, "panelHorizontal"), "nextPrayer");
    assert.equal(LayoutModel.presetForSurface(doc, "panelVertical"), "nextPrayer");

    for (const bad of ["", "   ", "{bad", "null", "[]", "42"]) {
        const loaded = LayoutModel.load(bad);
        assert.equal(loaded.version, 1);
        assert.deepEqual(loaded.surfaces, doc.surfaces, `fallback for ${bad}`);
    }
    assert.deepEqual(LayoutModel.load(undefined).surfaces, doc.surfaces);

    const raw = {
        version: 99,
        surfaces: {
            full: {
                sections: [
                    {
                        direction: "sideways",
                        align: "weird",
                        gap: "huge",
                        items: [
                            { type: "next.time", props: { size: "l", extra: 1 } },
                            { type: "future.element", props: { answer: 42 }, fit: "weird" },
                            { type: "no-props" },
                            null,
                            { props: {} },
                        ],
                    },
                    { notASection: true },
                ],
            },
            panelHorizontal: "nope",
        },
    };
    const normalized = LayoutModel.load(JSON.stringify(raw));
    assert.equal(normalized.version, 1);
    // Missing/panelInvalid surfaces fall back independently.
    assert.deepEqual(normalized.surfaces.panelHorizontal, doc.surfaces.panelHorizontal);
    assert.deepEqual(normalized.surfaces.panelVertical, doc.surfaces.panelVertical);
    const sections = normalized.surfaces.full.sections;
    assert.equal(sections.length, 1);
    assert.equal(sections[0].direction, "row");
    assert.equal(sections[0].align, "center");
    assert.equal(sections[0].gap, "s");
    assert.equal(sections[0].items.length, 3);
    // Known item: defaults merged, extra props preserved, valid enum kept.
    assert.deepEqual(sections[0].items[0], {
        type: "next.time",
        props: { size: "l", emphasis: "primary", extra: 1 },
        fit: "keep",
    });
    // Unknown item: kept untouched except normalized fit and props object.
    assert.deepEqual(sections[0].items[1], {
        type: "future.element",
        props: { answer: 42 },
        fit: "keep",
    });
    assert.deepEqual(sections[0].items[2], {
        type: "no-props",
        props: {},
        fit: "keep",
    });

    // Unknown fit value normalizes to keep; known hideTight survives.
    const fitDoc = LayoutModel.load(JSON.stringify({
        surfaces: { full: { sections: [{ direction: "row", align: "center", gap: "s", items: [
            { type: "next.icon", props: {}, fit: "hideTight" },
            { type: "next.icon", props: {}, fit: "bogus" },
        ] }] } },
    }));
    assert.equal(fitDoc.surfaces.full.sections[0].items[0].fit, "hideTight");
    assert.equal(fitDoc.surfaces.full.sections[0].items[1].fit, "keep");

    // Empty sections array is intentional and preserved.
    const empty = LayoutModel.load(JSON.stringify({ surfaces: { full: { sections: [] } } }));
    assert.deepEqual(empty.surfaces.full.sections, []);

    // Presets apply per surface only.
    const minimal = LayoutModel.applyPreset(doc, "panelHorizontal", "minimal");
    assert.equal(LayoutModel.presetForSurface(minimal, "panelHorizontal"), "minimal");
    assert.equal(LayoutModel.presetForSurface(minimal, "full"), "nextPrayer");
    assert.equal(LayoutModel.presetForSurface(doc, "panelHorizontal"), "nextPrayer", "input not mutated");

    const custom = LayoutModel.clone(minimal);
    custom.surfaces.panelHorizontal.sections[0].items.pop();
    assert.equal(LayoutModel.presetForSurface(custom, "panelHorizontal"), "custom");

    // Serialization round-trips and stays normalized.
    const roundTrip = LayoutModel.load(LayoutModel.serialize(normalized));
    assert.deepEqual(roundTrip, normalized);

    // makeItem creates manifest default props.
    const made = LayoutModel.makeItem("progress");
    assert.equal(made.type, "progress");
    assert.equal(made.props.variant, "line");
    assert.equal(made.fit, "keep");
    assert.equal(LayoutModel.makeItem("nope"), null);
    assert.equal(LayoutModel.clone(undefined), undefined);
});

const isPropVisible = (type, key, props) => Registry.propConditionMet(Registry.propsFor(type).find(p => p.key === key).visibleWhen, props);
test("conditional props are hidden when they have no effect for the variant", () => {
    // Countdown: "Include in" only applies to duration formats.
    for (const format of ["short", "long", "minutes"]) {
        assert.equal(isPropVisible("countdown", "prefix", { format }), true, format);
    }
    for (const format of ["clock", "until", "now"]) {
        assert.equal(isPropVisible("countdown", "prefix", { format }), false, format);
    }
    assert.equal(isPropVisible("countdown", "size", { format: "clock" }), true);
    // Progress: size and percentage only apply to the ring.
    assert.equal(isPropVisible("progress", "size", { variant: "line" }), false);
    assert.equal(isPropVisible("progress", "showPercent", { variant: "line" }), false);
    assert.equal(isPropVisible("progress", "thickness", { variant: "line" }), true);
    assert.equal(isPropVisible("progress", "size", { variant: "ring" }), true);
    assert.equal(isPropVisible("progress", "showPercent", { variant: "ring" }), true);
    // Props without a condition stay visible; unknown elements/keys are false.
    assert.equal(isPropVisible("next.time", "size", {}), true);
    assert.equal(Registry.propConditionMet(undefined, {}), true);
    assert.equal(Registry.propConditionMet({ key: "x", equals: "a" }, { x: "b" }), false);
    assert.equal(Registry.propConditionMet({ key: "x", in: ["a"] }, { x: "b" }), false);
});

test("bundled icons and applet metadata are complete", () => {
    const iconDir = resolve(root, "package/contents/icons");
    const maskFiles = [
        "prayer-fajr.svg", "prayer-sunrise.svg", "prayer-dhuhr.svg", "prayer-asr.svg",
        "prayer-maghrib.svg", "prayer-isha.svg",
        "ornament-star.svg", "ornament-arch.svg", "ornament-crescent.svg",
    ];
    for (const name of maskFiles) {
        const file = resolve(iconDir, name);
        assert.ok(existsSync(file), name);
        const svg = readFileSync(file, "utf8");
        assert.match(svg, /^<svg/, `${name} is SVG`);
        assert.ok(svg.includes('viewBox="0 0 24 24"'), `${name} uses the 24px grid`);
        assert.ok(!svg.includes("currentColor"), `${name} is baked for mask tinting`);
    }
    const appPng = readFileSync(resolve(iconDir, "app.png"));
    assert.equal(appPng.toString("latin1", 1, 4), "PNG");
    assert.deepEqual([appPng.readUInt32BE(16), appPng.readUInt32BE(20)], [256, 256]);
    const metadata = JSON.parse(readFileSync(resolve(root, "package/metadata.json"), "utf8"));
    assert.equal(metadata.KPlugin.Icon, "/icons/app.png");
    assert.ok(existsSync(resolve(root, "package/contents", metadata.KPlugin.Icon.replace(/^\//, ""))));
    // No Thmanyah font files may be bundled in the package.
    const fontDir = resolve(root, "package/contents/fonts");
    for (const name of ["ReemKufi-Variable.ttf", "OFL-ReemKufi.txt", "Vazirmatn-Variable.ttf", "OFL-Vazirmatn.txt", "NotoNaskhArabic-Variable.ttf", "OFL-NotoNaskhArabic.txt"]) {
        assert.ok(existsSync(resolve(fontDir, name)), name);
    }
});

test("theme presets have accessible token contrasts", () => {
    const list = ThemePresets.list();
    assert.deepEqual(list.map(t => t.id), ["sahar", "fajr", "layl", "ufuq", "khatt", "zellij", "sadu"]);
    assert.equal(ThemePresets.get("rawshan").id, "ufuq", "a replaced theme still resolves for saved settings");
    assert.equal(ThemePresets.get("nur").id, "nur", "a retired theme still resolves for saved settings");
    const luminance = hex => {
        const c = [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255)
            .map(v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4));
        return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
    };
    const contrast = (a, b) => {
        const x = luminance(a), y = luminance(b);
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
    };
    for (const theme of list) {
        for (const key of ["card", "gradientTop", "gradientBottom", "text", "muted", "accent", "onAccent", "track", "ornamentColor"]) {
            assert.match(theme[key], /^#[0-9A-Fa-f]{6}$/, `${theme.id}.${key}`);
        }
        for (const key of ["text", "muted", "accent"]) {
            assert.ok(contrast(theme[key], theme.card) >= 4.5, `${theme.id}.${key} contrast ${contrast(theme[key], theme.card).toFixed(2)}`);
        }
        assert.ok(contrast(theme.onAccent, theme.accent) >= 4.5, `${theme.id}.onAccent contrast`);
    }
    for (const id of ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"]) {
        const glaze = ThemePresets.glaze(id);
        assert.ok(contrast(glaze.ink, glaze.tile) >= 7, `${id} tile contrast`);
    }
    assert.equal(ThemePresets.get("nope").id, "sahar");
    assert.equal(ThemePresets.DEFAULT_ID, "sahar");
});

test("Sadu cloth is symmetric, with its own figure for each prayer", () => {
    const Sadu = loadQmlJs(resolve(root, "package/contents/ui/code/Sadu.js"));
    const seen = new Set();
    for (const id of ["fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha"]) {
        const rows = [];
        for (let row = 0; row < Sadu.ROWS; row++) {
            let line = "";
            for (let column = 0; column < Sadu.REPEAT; column++) {
                const stitch = Sadu.stitch(id, row, column);
                assert.ok(Sadu.COLORS[stitch], `${id} ${row},${column}`);
                assert.equal(Sadu.stitch(id, row, column - Sadu.REPEAT * 3), stitch, "repeats in both directions");
                if (row !== 1 && row !== Sadu.ROWS - 2) { // the dashes are two stitches wide
                    assert.equal(Sadu.stitch(id, row, Sadu.REPEAT - column), stitch, "same on the left and right");
                }
                line += stitch;
            }
            assert.ok(Sadu.COLORS[Sadu.thread(row)]);
            rows.push(line);
        }
        assert.deepEqual(rows, [...rows].reverse(), "same above and below");
        seen.add(rows.join());
    }
    assert.equal(seen.size, 6);
});

test("preview state is valid and built from live prayer data", () => {
    const state = PreviewState.make();
    assert.equal(state.isValid, true);
    assert.equal(state.locationName, "");
    assert.ok(state.next && state.next.id);
    assert.equal(state.hijri.year >= 1448 && state.hijri.year <= 1449, true);
});
