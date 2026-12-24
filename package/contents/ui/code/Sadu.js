.pragma library

// The cloth of the Sadu theme, stitch by stitch. It is a long strip, the same
// from its middle row outward: edge, dots, teeth, a line, and a wide middle
// with one figure for each prayer. Original figures in the manner of Al-Sadu.

var COLORS = { k: "#1A1012", r: "#B3282D", c: "#F5E8CF", o: "#F0A033" };
var MIDDLE = 11;
var EDGE = 9;          // rows on each side of the middle
var ROWS = MIDDLE + EDGE * 2;
var REPEAT = 16;       // columns from one figure to the next

// Each takes the distance from the figure's center: x and y, 0 to 5.
// Centers are squares: a small lozenge or a bare axis turns into a cross.
var FIGURES = {
    // A diamond.
    fajr: function (x, y) { return x + y === 5 || x + y === 4 ? "c" : heart(x, y); },
    // Two suns that rise from the lines above and below.
    sunrise: function (x, y) { var d = x + 5 - y; return d <= 3 ? "c" : d === 4 ? "o" : ""; },
    // An eight-pointed star.
    dhuhr: function (x, y) { return heart(x, y) || (Math.max(x, y) <= 3 || x + y <= 5 ? "c" : ""); },
    // An hourglass, and the same lying down.
    asr: function (x, y) { return x < y ? "c" : x === y ? "o" : ""; },
    maghrib: function (x, y) { return y < x ? "c" : x === y ? "o" : ""; },
    // A window with a lamp.
    isha: function (x, y) { return Math.max(x, y) === 5 && Math.min(x, y) < 4 || x + y === 4 ? "c" : heart(x, y); }
};
function heart(x, y) {
    return x <= 1 && y <= 1 ? "o" : "";
}

function figure(id, x, y) {
    return (FIGURES[id] || FIGURES.fajr)(Math.abs(x), Math.abs(y));
}

function middle(id, row, column) {
    var y = row - (MIDDLE - 1) / 2;
    var x = ((column % REPEAT) + REPEAT) % REPEAT - REPEAT / 2;
    var stitch = figure(id, x, y);
    if (Math.abs(x) <= 5 && stitch) {
        return stitch;
    }
    // A square between two figures.
    return heart(REPEAT / 2 - Math.abs(x), Math.abs(y)) || "r";
}

// The stitch at a place in the whole strip, as a key of COLORS.
function stitch(id, row, column) {
    var edge = Math.min(row, ROWS - 1 - row);
    if (edge >= EDGE) {
        return middle(id, row - EDGE, column);
    }
    switch (edge) {
    case 0: return "k";
    case 1: return ((column % 4) + 4) % 4 < 2 ? "c" : "k";
    case 2: return "k";
    case 7: return "k";
    case 8: return "o";
    }
    // Teeth, 8 columns wide, that point to the edge of the strip.
    var at = Math.abs(((column % 8) + 8) % 8 - 4);
    return at <= edge - 3 ? "c" : "k";
}
// The color of a bare thread in a row.
function thread(row) {
    var edge = Math.min(row, ROWS - 1 - row);
    return edge >= EDGE ? "r" : edge === 8 ? "o" : edge % 2 === 1 ? "c" : "k";
}
