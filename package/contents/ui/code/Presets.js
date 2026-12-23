.pragma library
.import "ElementRegistry.js" as Registry

var NAMES = ["nextPrayer", "minimal", "allPrayers", "hero"];
var DEFAULT_PRESET = "nextPrayer";

function item(type, props, fit) {
    return { type: type, props: props || {}, fit: fit || "keep" };
}

function section(direction, align, gap, items) {
    return { direction: direction, align: align, gap: gap, items: items };
}

function nextPrayer() {
    return {
        panelHorizontal: {
            sections: [
                section("row", "center", "s", [
                    item("next.icon", { size: "m" }),
                    item("next.name", { size: "m", emphasis: "primary", showTomorrowHint: true }),
                    item("next.time", { size: "m", emphasis: "primary" }),
                    item("countdown", { format: "short", prefix: true, size: "s", emphasis: "accent" })
                ])
            ]
        },
        panelVertical: {
            sections: [
                section("column", "center", "xs", [
                    item("next.icon", { size: "s" }),
                    item("next.time", { size: "xs", emphasis: "primary" }),
                    item("countdown", { format: "short", prefix: false, size: "xs", emphasis: "accent" })
                ])
            ]
        },
        full: {
            sections: [
                section("row", "center", "s", [
                    item("ornament", { variant: "badge", size: "m" }),
                    item("label", { variant: "title", size: "m", emphasis: "muted" })
                ]),
                section("row", "center", "s", [
                    item("next.icon", { size: "xl" }),
                    item("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true }),
                    item("next.time", { size: "xl", emphasis: "primary" })
                ]),
                section("row", "center", "xs", [
                    item("countdown", { format: "short", prefix: true, size: "m", emphasis: "accent" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "line", thickness: "m", showPercent: false, size: "l" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "nameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "center", "m", [
                    item("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                    item("gregorian.date", { style: "date", size: "s", emphasis: "muted" })
                ])
            ]
        }
    };
}

function minimal() {
    return {
        panelHorizontal: {
            sections: [
                section("row", "center", "xs", [
                    item("next.icon", { size: "s" }),
                    item("next.time", { size: "m", emphasis: "primary" })
                ])
            ]
        },
        panelVertical: {
            sections: [
                section("column", "center", "xs", [
                    item("next.icon", { size: "s" }),
                    item("next.time", { size: "xs", emphasis: "primary" })
                ])
            ]
        },
        full: {
            sections: [
                section("row", "center", "s", [
                    item("next.icon", { size: "l" }),
                    item("next.time", { size: "xl", emphasis: "primary" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "line", thickness: "m", showPercent: false, size: "l" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "nameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "center", "s", [
                    item("label", { variant: "status", size: "xs", emphasis: "muted" })
                ])
            ]
        }
    };
}

function allPrayers() {
    return {
        panelHorizontal: {
            sections: [
                section("row", "center", "s", [
                    item("next.icon", { size: "s" }),
                    item("prayer.list", { orientation: "horizontal", content: "iconTime", showSunrise: false, highlightNext: true, size: "s" })
                ])
            ]
        },
        panelVertical: {
            sections: [
                section("column", "center", "xs", [
                    item("next.icon", { size: "s" }),
                    item("next.time", { size: "xs", emphasis: "primary" }),
                    item("prayer.list", { orientation: "vertical", content: "time", showSunrise: false, highlightNext: true, size: "xs" })
                ])
            ]
        },
        full: {
            sections: [
                section("row", "center", "s", [
                    item("ornament", { variant: "badge", size: "m" }),
                    item("label", { variant: "title", size: "m", emphasis: "muted" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "nameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "center", "m", [
                    item("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                    item("gregorian.date", { style: "date", size: "s", emphasis: "muted" })
                ])
            ]
        }
    };
}

function hero() {
    return {
        panelHorizontal: {
            sections: [
                section("row", "center", "s", [
                    item("next.icon", { size: "m" }),
                    item("next.name", { size: "m", emphasis: "primary", showTomorrowHint: true }),
                    item("countdown", { format: "short", prefix: true, size: "m", emphasis: "accent" })
                ])
            ]
        },
        panelVertical: {
            sections: [
                section("column", "center", "xs", [
                    item("next.icon", { size: "s" }),
                    item("next.name", { size: "xs", emphasis: "primary", showTomorrowHint: false }),
                    item("countdown", { format: "short", prefix: false, size: "xs", emphasis: "accent" })
                ])
            ]
        },
        full: {
            sections: [
                section("row", "center", "s", [
                    item("ornament", { variant: "badge", size: "m" }),
                    item("label", { variant: "title", size: "m", emphasis: "muted" })
                ]),
                section("row", "center", "m", [
                    item("next.icon", { size: "xxl" }),
                    item("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true }),
                    item("next.time", { size: "xl", emphasis: "primary" })
                ]),
                section("row", "center", "xs", [
                    item("countdown", { format: "short", prefix: true, size: "l", emphasis: "accent" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "line", thickness: "m", showPercent: false, size: "l" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "nameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "center", "m", [
                    item("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                    item("gregorian.date", { style: "full", size: "s", emphasis: "muted" })
                ])
            ]
        }
    };
}

var BUILDERS = {
    nextPrayer: nextPrayer,
    minimal: minimal,
    allPrayers: allPrayers,
    hero: hero
};

function list() {
    return NAMES.slice();
}

function get(name) {
    var fn = BUILDERS[name] || BUILDERS[DEFAULT_PRESET];
    return fn();
}

function defaultLayout() {
    return { version: 1, surfaces: get(DEFAULT_PRESET) };
}
