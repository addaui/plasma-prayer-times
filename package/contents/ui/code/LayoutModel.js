.pragma library
.import "ElementRegistry.js" as Registry
.import "Presets.js" as Presets
.import "Bands.js" as Bands

var SURFACES = ["panelHorizontal", "panelVertical", "full"];
var VERSION = 1;

function clone(value) {
    if (value === undefined) {
        return undefined;
    }
    return JSON.parse(JSON.stringify(value));
}

function numberIn(value, min, max) {
    return typeof value === "number" && isFinite(value) ? Math.max(min, Math.min(max, value)) : undefined;
}

// Optional exact adjustments; anything left at its default is not stored.
var STYLE_RANGES = {
    before: [-40, 80, 0], after: [-40, 80, 0], shift: [-40, 40, 0], opacity: [0.1, 1, 1], weight: [100, 900, 0], width: [0, 600, 0]
};

function normalizeStyle(raw) {
    if (!raw || typeof raw !== "object") {
        return null;
    }
    var out = {};
    for (var key in STYLE_RANGES) {
        var range = STYLE_RANGES[key];
        var value = numberIn(raw[key], range[0], range[1]);
        if (value !== undefined && raw[key] !== range[2]) {
            out[key] = value;
        }
    }
    if (typeof raw.color === "string" && /^#[0-9A-Fa-f]{6}$/.test(raw.color)) {
        out.color = raw.color;
    }
    if (["start", "center", "end"].indexOf(raw.align) >= 0) {
        out.align = raw.align; // the words in the box; the box then takes the free space
    }
    return Object.keys(out).length > 0 ? out : null;
}

function normalizeItem(raw) {
    if (!raw || typeof raw !== "object" || typeof raw.type !== "string" || raw.type.length === 0) {
        return null;
    }
    var fit = raw.fit === "hideTight" ? "hideTight" : "keep";
    if (!Registry.has(raw.type)) {
        var unknown = clone(raw);
        unknown.fit = fit;
        if (!unknown.props || typeof unknown.props !== "object") {
            unknown.props = {};
        }
        return unknown;
    }
    var props = Registry.defaultProps(raw.type);
    if (raw.props && typeof raw.props === "object") {
        for (var key in raw.props) {
            if (Object.prototype.hasOwnProperty.call(raw.props, key)) {
                props[key] = raw.props[key];
            }
        }
    }
    var item = { type: raw.type, props: props, fit: fit };
    var style = normalizeStyle(raw.style);
    if (style) {
        item.style = style;
    }
    return item;
}

function normalizeSection(raw) {
    if (!raw || typeof raw !== "object" || !Array.isArray(raw.items)) {
        return null;
    }
    var direction = ["row", "column", "auto"].indexOf(raw.direction) >= 0 ? raw.direction : "row";
    var align = ["start", "center", "end", "stretch"].indexOf(raw.align) >= 0 ? raw.align : "center";
    var gap = ["xs", "s", "m", "l"].indexOf(raw.gap) >= 0 ? raw.gap : numberIn(raw.gap, 0, 80);
    if (gap === undefined) {
        gap = "s";
    }
    var items = [];
    if (Array.isArray(raw.items)) {
        for (var i = 0; i < raw.items.length; i++) {
            var item = normalizeItem(raw.items[i]);
            if (item) {
                items.push(item);
            }
        }
    }
    var out = { direction: direction, align: align, gap: gap, items: items };
    var before = numberIn(raw.before, -40, 80);
    if (before) {
        out.before = before;
    }
    // Rows that stand beside others, see Bands.js.
    if (numberIn(raw.band, 1, 999) !== undefined && numberIn(raw.col, 0, 99) !== undefined) {
        out.band = Math.round(numberIn(raw.band, 1, 999));
        out.col = Math.round(numberIn(raw.col, 0, 99));
        if (numberIn(raw.colWidth, 0, 600)) {
            out.colWidth = numberIn(raw.colWidth, 0, 600);
        }
        if (numberIn(raw.colGap, 0, 80) !== undefined) {
            out.colGap = numberIn(raw.colGap, 0, 80);
        }
        if (["start", "end"].indexOf(raw.colAlign) >= 0) {
            out.colAlign = raw.colAlign;
        }
    }
    return out;
}

function normalizeSurface(raw, surfaceName) {
    var fallback = Presets.get("nextPrayer")[surfaceName];
    if (!raw || typeof raw !== "object" || !Array.isArray(raw.sections)) {
        return clone(fallback);
    }
    var sections = [];
    for (var i = 0; i < raw.sections.length; i++) {
        var section = normalizeSection(raw.sections[i]);
        if (section) {
            sections.push(section);
        }
    }
    var out = { sections: Bands.tidy(sections) };
    // Exact space between rows and around the popup, when the user set it.
    var spacing = numberIn(raw.spacing, 0, 80);
    if (spacing !== undefined) {
        out.spacing = spacing;
    }
    var padding = numberIn(raw.padding, 0, 60);
    if (padding !== undefined) {
        out.padding = padding;
    }
    return out;
}

function normalizeDoc(raw) {
    var out = { version: VERSION, surfaces: {} };
    var surfaces = raw && typeof raw === "object" && raw.surfaces && typeof raw.surfaces === "object" ? raw.surfaces : null;
    for (var i = 0; i < SURFACES.length; i++) {
        var name = SURFACES[i];
        out.surfaces[name] = normalizeSurface(surfaces ? surfaces[name] : null, name);
    }
    return out;
}

function defaults() {
    return normalizeDoc(Presets.defaultLayout());
}

function load(jsonString) {
    if (typeof jsonString !== "string" || jsonString.trim().length === 0) {
        return defaults();
    }
    var parsed = null;
    try {
        parsed = JSON.parse(jsonString);
    } catch (e) {
        return defaults();
    }
    return normalizeDoc(parsed);
}

function serialize(doc) {
    return JSON.stringify(normalizeDoc(doc));
}

function applyPreset(doc, surfaceName, presetName) {
    var out = normalizeDoc(doc);
    if (SURFACES.indexOf(surfaceName) < 0) {
        return out;
    }
    var preset = Presets.get(presetName);
    out.surfaces[surfaceName] = normalizeSurface(preset[surfaceName], surfaceName);
    return out;
}

function presetForSurface(doc, surfaceName) {
    var normalized = normalizeDoc(doc);
    var target = JSON.stringify(normalized.surfaces[surfaceName]);
    var names = Presets.list();
    for (var i = 0; i < names.length; i++) {
        var candidate = normalizeSurface(Presets.get(names[i])[surfaceName], surfaceName);
        if (JSON.stringify(candidate) === target) {
            return names[i];
        }
    }
    return "custom";
}

function makeItem(type) {
    if (!Registry.has(type)) {
        return null;
    }
    var manifest = Registry.get(type);
    return { type: type, props: Registry.defaultProps(type), fit: manifest.defaultFit || "keep" };
}
