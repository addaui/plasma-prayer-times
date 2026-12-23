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
        id: "rawshan",
        name: "Rawshan",
        nameAr: "روشن",
        scene: "rawshan",
        card: "#24132E",
        gradientTop: "#2F1838",
        gradientBottom: "#1A0D24",
        text: "#FAEDF0",
        muted: "#DCCBDE",
        accent: "#FFB27A",
        onAccent: "#2A1230",
        track: "#4A3154",
        ornamentColor: "#FFB27A"
    }
];

// Picker order: the two light themes, then the two dark ones.
var OFFERED = ["sahar", "fajr", "layl", "rawshan"];

var DEFAULT_ID = "sahar";

function list() {
    return OFFERED.map(get);
}

function get(id) {
    for (var i = 0; i < PRESETS.length; i++) {
        if (PRESETS[i].id === id) {
            return PRESETS[i];
        }
    }
    return PRESETS[0];
}
