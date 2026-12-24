.pragma library

var PRESETS = [
    {
        id: "sahar",
        name: "Sahar",
        nameAr: "سحر",
        card: "#F6F1E7",
        gradientTop: "#F7F2E8",
        gradientBottom: "#E4ECE3",
        text: "#1E2B24",
        muted: "#5C6A61",
        accent: "#0F6B4F",
        onAccent: "#FFFFFF",
        track: "#CFDDD3",
        ornamentColor: "#0F6B4F"
    },
    {
        id: "layl",
        name: "Layl",
        nameAr: "ليل",
        card: "#101A2B",
        gradientTop: "#142238",
        gradientBottom: "#0A1220",
        text: "#F3E9D2",
        muted: "#9CAAC0",
        accent: "#E0B25B",
        onAccent: "#1A1408",
        track: "#2C3A52",
        ornamentColor: "#E0B25B"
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
        card: "#EEF2F9",
        gradientTop: "#F3F6FB",
        gradientBottom: "#E1E8F4",
        text: "#1C2639",
        muted: "#59667D",
        accent: "#5368AA",
        onAccent: "#FFFFFF",
        track: "#D3DCEC",
        ornamentColor: "#5368AA"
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
    }
];

// Picker order: light themes, then dark. A theme with a `scene` brings its own
// popup design (Scene*.qml).
var OFFERED = ["sahar", "fajr", "layl", "ufuq", "khatt", "zellij"];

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
