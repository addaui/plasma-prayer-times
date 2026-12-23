.pragma library
.import "ElementRegistry.js" as Registry
.import "Presets.js" as Presets

var SURFACES = ["panelHorizontal", "panelVertical", "full"];
var VERSION = 1;

function clone(value) {
    if (value === undefined) {
        return undefined;
    }
    return JSON.parse(JSON.stringify(value));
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
    return { type: raw.type, props: props, fit: fit };
}

function normalizeSection(raw) {
    if (!raw || typeof raw !== "object" || !Array.isArray(raw.items)) {
        return null;
    }
    var direction = ["row", "column", "auto"].indexOf(raw.direction) >= 0 ? raw.direction : "row";
    var align = ["start", "center", "end", "stretch"].indexOf(raw.align) >= 0 ? raw.align : "center";
    var gap = ["xs", "s", "m", "l"].indexOf(raw.gap) >= 0 ? raw.gap : "s";
    var items = [];
    if (Array.isArray(raw.items)) {
        for (var i = 0; i < raw.items.length; i++) {
            var item = normalizeItem(raw.items[i]);
            if (item) {
                items.push(item);
            }
        }
    }
    return { direction: direction, align: align, gap: gap, items: items };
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
    return { sections: sections };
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
