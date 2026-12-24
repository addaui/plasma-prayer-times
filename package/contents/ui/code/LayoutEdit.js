.pragma library
.import "Bands.js" as Bands

// Edits on one surface ({ sections: [{ items }] }), in place. A drop target is
//   { row, index }                 inside a row
//   { row, newRow: true, band?, col? }   a new row there, in that column if given
//   { beside: row, col }           a new column in that row's band, at place `col`
// New rows take `align` from the target. Functions that place an item return
// where it ended up.

function emptyRow() {
    return { direction: "row", align: "center", gap: "s", items: [] };
}

function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
}

// Puts a row where the target says.
function placeRow(surface, row, target) {
    var rows = surface.sections;
    Bands.clear(row);
    if (target && target.beside !== undefined && rows[target.beside]) {
        var place = Bands.find(rows, target.beside);
        var band = place.band;
        var id = rows[band.first].band;
        if (!id) {
            id = 1 + rows.reduce(function (max, r) { return Math.max(max, r.band || 0); }, 0);
            rows[band.first].band = id;
        }
        var at = band.last + 1;
        band.columns.forEach(function (column, c) {
            column.forEach(function (r) { rows[r].col = c < target.col ? c : c + 1; });
            if (c === target.col) {
                at = column[0];
            }
        });
        row.band = id;
        row.col = Math.min(target.col, band.columns.length);
        rows.splice(at, 0, row);
        return;
    }
    if (target && target.band) {
        row.band = target.band;
        row.col = target.col;
    }
    rows.splice(target && target.row !== undefined ? clamp(target.row, 0, rows.length) : rows.length, 0, row);
}

function makesRow(surface, target) {
    return !target || target.newRow || target.beside !== undefined || surface.sections.length === 0;
}

function insert(surface, item, target) {
    var rows = surface.sections;
    if (makesRow(surface, target)) {
        var row = emptyRow();
        if (target && target.align) {
            row.align = target.align;
        }
        row.items.push(item);
        placeRow(surface, row, target);
        return { row: rows.indexOf(row), index: 0 };
    }
    var r = clamp(target.row, 0, rows.length - 1);
    var i = target.index === undefined ? rows[r].items.length : clamp(target.index, 0, rows[r].items.length);
    rows[r].items.splice(i, 0, item);
    return { row: r, index: i };
}

function has(surface, row, index) {
    return !!surface.sections[row] && surface.sections[row].items[index] !== undefined;
}

// Taking the last block out of a row removes the row.
function remove(surface, row, index) {
    if (!has(surface, row, index)) {
        return false;
    }
    surface.sections[row].items.splice(index, 1);
    if (surface.sections[row].items.length === 0) {
        surface.sections.splice(row, 1);
    }
    return true;
}

function move(surface, row, index, target) {
    if (!has(surface, row, index) || !target) {
        return null;
    }
    var rows = surface.sections;
    var source = rows[row];
    if (makesRow(surface, target)) {
        if (source.items.length === 1) {
            return { row: moveRowTo(surface, row, target), index: 0 };
        }
        return insert(surface, source.items.splice(index, 1)[0], target);
    }
    if (target.row === row) {
        var item = source.items.splice(index, 1)[0];
        var i = target.index === undefined ? source.items.length : target.index > index ? target.index - 1 : target.index;
        i = clamp(i, 0, source.items.length);
        source.items.splice(i, 0, item);
        return { row: row, index: i };
    }
    var moved = source.items[index];
    var to = insert(surface, moved, target);
    var landed = rows[to.row];
    source.items.splice(index, 1);
    if (source.items.length === 0) {
        rows.splice(row, 1);
    }
    return { row: rows.indexOf(landed), index: to.index };
}

// A whole row, with its own settings, to a "new row" or "beside" target.
function moveRowTo(surface, row, target) {
    var rows = surface.sections;
    var source = rows[row];
    if (!source || !target) {
        return -1;
    }
    var keys = JSON.parse(JSON.stringify(source));
    delete keys.items;
    var copy = keys;
    copy.items = source.items;
    placeRow(surface, copy, target);
    rows.splice(rows.indexOf(source), 1);
    return rows.indexOf(copy);
}

// One step up or down: inside its column, then out of the band, then past the
// next row or band. Returns the row's new place.
function moveRow(surface, row, delta) {
    var rows = surface.sections;
    var place = Bands.find(rows, row);
    if (!place) {
        return -1;
    }
    var next = place.rows[place.rows.indexOf(row) + delta];
    if (next !== undefined) {
        return moveRowTo(surface, row, { row: delta > 0 ? next + 1 : next, band: rows[row].band, col: rows[row].col });
    }
    if (place.band.columns.length > 1) {
        return moveRowTo(surface, row, { row: delta > 0 ? place.band.last + 1 : place.band.first });
    }
    var other = Bands.group(rows)[place.index + delta];
    return other ? moveRowTo(surface, row, { row: delta > 0 ? other.last + 1 : other.first }) : row;
}

// Puts a row beside the one above it (or below, for the first), as a new column.
function moveBeside(surface, row) {
    var place = Bands.find(surface.sections, row);
    var bands = Bands.group(surface.sections);
    var other = place && (bands[place.index - 1] || bands[place.index + 1]);
    if (!other || place.band.columns.length > 1) {
        return row;
    }
    return moveRowTo(surface, row, { beside: other.first, col: other.columns.length });
}

function duplicate(surface, row, index) {
    if (!has(surface, row, index)) {
        return null;
    }
    var copy = JSON.parse(JSON.stringify(surface.sections[row].items[index]));
    surface.sections[row].items.splice(index + 1, 0, copy);
    return { row: row, index: index + 1 };
}

// Undo history of JSON strings. Changes with the same key in quick succession
// (dragging one slider) count as one step.
function History(limit) {
    this.limit = limit || 60;
    this.reset();
}
History.prototype.reset = function () {
    this.past = [];
    this.future = [];
    this.key = "";
    this.at = 0;
};
History.prototype.record = function (before, key, nowMs) {
    var same = !!key && key === this.key && nowMs - this.at < 900;
    this.key = key || "";
    this.at = nowMs;
    this.future = [];
    if (!same) {
        this.past.push(before);
        if (this.past.length > this.limit) {
            this.past.shift();
        }
    }
};
History.prototype.undo = function (current) {
    if (this.past.length === 0) {
        return null;
    }
    this.key = "";
    this.future.push(current);
    return this.past.pop();
};
History.prototype.redo = function (current) {
    if (this.future.length === 0) {
        return null;
    }
    this.key = "";
    this.past.push(current);
    return this.future.pop();
};
