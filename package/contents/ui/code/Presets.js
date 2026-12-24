.pragma library
.import "ElementRegistry.js" as Registry

var NAMES = ["nextPrayer", "minimal", "allPrayers", "hero", "sideBySide"];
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
                section("row", "center", "m", [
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
                section("row", "stretch", "m", [
                    item("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true }),
                    item("next.time", { size: "l", emphasis: "primary" })
                ]),
                section("row", "start", "s", [
                    item("countdown", { format: "long", prefix: true, size: "m", emphasis: "muted" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "arc", thickness: "m", showPercent: false, size: "l" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "stretch", "m", [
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
                section("row", "stretch", "m", [
                    item("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true }),
                    item("next.time", { size: "l", emphasis: "primary" })
                ]),
                section("row", "start", "s", [
                    item("countdown", { format: "long", prefix: true, size: "m", emphasis: "muted" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "arc", thickness: "m", showPercent: false, size: "l" })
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
                section("row", "stretch", "m", [
                    item("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                    item("gregorian.date", { style: "date", size: "s", emphasis: "muted" })
                ]),
                section("row", "stretch", "s", [
                    item("divider", {})
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "m" })
                ])
            ]
        }
    };
}

function hero() {
    return {
        panelHorizontal: {
            sections: [
                section("row", "center", "m", [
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
                    item("next.name", { size: "xxl", emphasis: "primary", showTomorrowHint: true })
                ]),
                section("row", "center", "s", [
                    item("next.time", { size: "l", emphasis: "primary" })
                ]),
                section("row", "center", "s", [
                    item("countdown", { format: "long", prefix: true, size: "m", emphasis: "muted" })
                ]),
                section("row", "stretch", "s", [
                    item("progress", { variant: "arc", thickness: "m", showPercent: false, size: "l" })
                ]),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "stretch", "m", [
                    item("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                    item("gregorian.date", { style: "date", size: "s", emphasis: "muted" })
                ])
            ]
        }
    };
}

// Rows stacked beside one tall block.
function column(col, row) {
    row.band = 1;
    row.col = col;
    return row;
}

function sideBySide() {
    var lines = function (size) {
        return [
            column(0, section("row", "start", "s", [
                item("next.name", { size: size, emphasis: "primary", showTomorrowHint: false }),
                item("next.time", { size: size, emphasis: "primary" })
            ])),
            column(0, section("row", "start", "s", [
                item("countdown", { format: "short", prefix: true, size: size === "s" ? "xs" : "s", emphasis: "accent" })
            ]))
        ];
    };
    return {
        panelHorizontal: {
            sections: lines("s").concat([
                column(1, section("row", "center", "s", [item("next.icon", { size: "m" })]))
            ])
        },
        panelVertical: minimal().panelVertical,
        full: {
            sections: [
                column(0, section("row", "start", "s", [
                    item("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true })
                ])),
                column(0, section("row", "start", "s", [
                    item("countdown", { format: "long", prefix: true, size: "m", emphasis: "muted" })
                ])),
                column(1, section("row", "center", "s", [
                    item("progress", { variant: "ring", thickness: "m", showPercent: false, size: "xl" })
                ])),
                section("row", "stretch", "s", [
                    item("prayer.list", { orientation: "vertical", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "m" })
                ]),
                section("row", "stretch", "s", [
                    item("dua", { size: "s", emphasis: "muted", showSource: true })
                ])
            ]
        }
    };
}

var BUILDERS = {
    nextPrayer: nextPrayer,
    minimal: minimal,
    allPrayers: allPrayers,
    hero: hero,
    sideBySide: sideBySide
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
