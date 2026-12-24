.pragma library

// Rows that stand beside each other. A layout stays a flat list of rows; rows
// that share a `band` number form columns, in the order of their `col`. Builds
// that do not know about bands simply show the rows below each other.

// Belong to a whole column; kept on its first row.
var COLUMN_KEYS = ["colWidth", "colGap", "colAlign"];

// [{ first, last, columns: [[row, ...], ...] }] in reading order.
function group(sections) {
    var out = [];
    for (var i = 0; i < sections.length; i++) {
        var s = sections[i];
        var last = out[out.length - 1];
        if (s.band && last && sections[last.first].band === s.band) {
            var col = last.columns[last.columns.length - 1];
            if ((sections[col[0]].col || 0) === (s.col || 0)) {
                col.push(i);
            } else {
                last.columns.push([i]);
            }
            last.last = i;
        } else {
            out.push({ first: i, last: i, columns: [[i]] });
        }
    }
    return out;
}

// The band and column that hold a row.
function find(sections, row) {
    var bands = group(sections);
    for (var b = 0; b < bands.length; b++) {
        for (var c = 0; c < bands[b].columns.length; c++) {
            if (bands[b].columns[c].indexOf(row) >= 0) {
                return { band: bands[b], index: b, col: c, rows: bands[b].columns[c] };
            }
        }
    }
    return null;
}

function clear(section) {
    ["band", "col"].concat(COLUMN_KEYS).forEach(function (key) { delete section[key]; });
}

// Numbers bands and columns from the start, and dissolves bands of one column.
function tidy(sections) {
    group(sections).forEach(function (band, b) {
        band.columns.forEach(function (rows, c) {
            var own = {};
            rows.forEach(function (r) {
                COLUMN_KEYS.forEach(function (key) {
                    if (own[key] === undefined && sections[r][key] !== undefined) {
                        own[key] = sections[r][key];
                    }
                });
            });
            rows.forEach(function (r, i) {
                clear(sections[r]);
                if (band.columns.length > 1) {
                    sections[r].band = b + 1;
                    sections[r].col = c;
                    for (var key in i === 0 ? own : {}) {
                        sections[r][key] = own[key];
                    }
                }
            });
        });
    });
    return sections;
}
