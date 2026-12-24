.pragma library

var PRESETS = [
    {
        id: "sahar",
        name: "Sahar",
        nameAr: "سحر",
        scene: "sahar",
        card: "#F4E6D2",
        gradientTop: "#F4E6D2",
        gradientBottom: "#EBD6BA",
        text: "#2E1B10",
        muted: "#6B5140",
        accent: "#0E5A50",
        onAccent: "#FFFFFF",
        track: "#DEC9AE",
        ornamentColor: "#0E5A50"
    },
    {
        id: "layl",
        name: "Layl",
        nameAr: "ليل",
        scene: "layl",
        card: "#0B1026",
        gradientTop: "#111942",
        gradientBottom: "#0B1026",
        text: "#F1F0FA",
        muted: "#A0A6CC",
        accent: "#F2C879",
        onAccent: "#1E1608",
        track: "#2A3158",
        ornamentColor: "#F2C879"
    },
    {
        id: "nur",
        retired: true, // still resolves for saved settings, no longer offered
        name: "Nūr",
        nameAr: "نور",
        card: "#F4EBDD",
        gradientTop: "#F7F0E4",
        gradientBottom: "#EADCC6",
        text: "#2B2519",
        muted: "#6E624F",
        accent: "#9A5A27",
        onAccent: "#FFF8ED",
        track: "#E0D0B8",
        ornamentColor: "#9A5A27"
    },
    {
        id: "fajr",
        name: "Fajr",
        nameAr: "فجر",
        scene: "fajr",
        card: "#F6F4FC",
        gradientTop: "#EEEBFF",
        gradientBottom: "#FFEDE8",
        text: "#23213F",
        muted: "#5D5A7C",
        accent: "#5443B0",
        onAccent: "#FFFFFF",
        track: "#DCD8EE",
        ornamentColor: "#5443B0"
    },
    {
        id: "ufuq",
        name: "Ufuq",
        nameAr: "أفق",
        scene: "ufuq",
        card: "#12131C",
        gradientTop: "#12131C",
        gradientBottom: "#12131C",
        text: "#ECECF3",
        muted: "#A9ABBA",
        accent: "#F6A85C",
        onAccent: "#23130A",
        track: "#2E3040",
        ornamentColor: "#F6A85C"
    },
    {
        id: "khatt",
        name: "Khatt",
        nameAr: "خط",
        scene: "khatt",
        card: "#0E2A25",
        gradientTop: "#0E2A25",
        gradientBottom: "#0E2A25",
        text: "#F6EFDC",
        muted: "#A3BBB2",
        accent: "#F4B63F",
        onAccent: "#23190A",
        track: "#2C4D46",
        ornamentColor: "#F4B63F"
    },
    {
        id: "zellij",
        name: "Zellij",
        nameAr: "زليج",
        scene: "zellij",
        card: "#1B1622",
        gradientTop: "#1B1622",
        gradientBottom: "#1B1622",
        text: "#F4EEF9",
        muted: "#B4AAC0",
        accent: "#FF9E6B",
        onAccent: "#2B0F1E",
        track: "#3A3145",
        ornamentColor: "#FF9E6B"
    },
    {
        id: "sadu",
        name: "Sadu",
        nameAr: "سدو",
        scene: "sadu",
        card: "#6E171C",
        gradientTop: "#7A1B20",
        gradientBottom: "#5E1318",
        text: "#FBF0DC",
        muted: "#DDB5A0",
        accent: "#F4B04A",
        onAccent: "#2A0F0C",
        track: "#8F3A3A",
        ornamentColor: "#F4B04A"
    }
];

// Picker order: light themes, then dark. A theme with a `scene` brings its own
// popup design (Scene*.qml).
var OFFERED = ["sahar", "fajr", "layl", "ufuq", "khatt", "zellij", "sadu"];

// Themes that were replaced; a saved id keeps working.
var ALIASES = { rawshan: "ufuq" };

// The Zellij tile and ink colors of each prayer.
var GLAZES = {
    fajr: { tile: "#A9A6F2", ink: "#17133A" },
    sunrise: { tile: "#F5B3C2", ink: "#3A1026" },
    dhuhr: { tile: "#FFD05C", ink: "#33240A" },
    asr: { tile: "#FFAE57", ink: "#33190A" },
    maghrib: { tile: "#FF8F6E", ink: "#2B0F1E" },
    isha: { tile: "#8CBBEF", ink: "#0E1C38" }
};

function glaze(id) {
    return GLAZES[id] || GLAZES.fajr;
}

// Fajr's four drifting colors for each prayer; all light enough for dark text.
var DAWNS = {
    fajr: ["#C9D4FF", "#E9CDF8", "#FFD3C8", "#BFE3F5"],
    sunrise: ["#FFE0B0", "#FFC4BE", "#FFE9D2", "#CFE4FF"],
    dhuhr: ["#BDE5FF", "#FFF0B8", "#D2F2E4", "#C6DCFF"],
    asr: ["#FFDF9F", "#FFCBA8", "#F7EBC8", "#CDE8DE"],
    maghrib: ["#FFBDA9", "#F6B2D0", "#FFD9A3", "#CDBBF2"],
    isha: ["#BFC8F5", "#D5C2F0", "#B9DDF0", "#E6D0F5"]
};

function dawn(id) {
    return DAWNS[id] || DAWNS.fajr;
}

var DEFAULT_ID = "sahar";

function list() {
    return OFFERED.map(get);
}

function get(id) {
    id = ALIASES[id] || id;
    for (var i = 0; i < PRESETS.length; i++) {
        if (PRESETS[i].id === id) {
            return PRESETS[i];
        }
    }
    return PRESETS[0];
}
