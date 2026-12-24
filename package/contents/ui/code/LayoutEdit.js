.pragma library

// Edits on one surface ({ sections: [{ items }] }), in place. A drop target is
// { row, index } inside a row, or { row, newRow: true, align } for a new row there.
// Functions that place an item return where it ended up.

function emptyRow() {
    return { direction: "row", align: "center", gap: "s", items: [] };
}

function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
}

function insert(surface, item, target) {
    var rows = surface.sections;
    if (!target || target.newRow || rows.length === 0) {
        var at = target ? clamp(target.row, 0, rows.length) : rows.length;
        var row = emptyRow();
        if (target && target.align) {
            row.align = target.align;
        }
        row.items.push(item);
        rows.splice(at, 0, row);
        return { row: at, index: 0 };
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
    var source = surface.sections[row];
    var alone = source.items.length === 1;
    var to = { row: target.row, index: target.index, newRow: target.newRow, align: target.align };
    if (to.newRow && alone) {
        // Moving a whole one-block row keeps the row's own settings.
        var at = to.row > row ? to.row - 1 : to.row;
        moveRow(surface, row, at);
        return { row: at, index: 0 };
    }
    if (!to.newRow && to.row === row) {
        var item = source.items.splice(index, 1)[0];
        var i = to.index === undefined ? source.items.length : to.index > index ? to.index - 1 : to.index;
        i = clamp(i, 0, source.items.length);
        source.items.splice(i, 0, item);
        return { row: row, index: i };
    }
    var moved = source.items[index];
    remove(surface, row, index);
    if (alone && to.row > row) {
        to.row -= 1;
    }
    return insert(surface, moved, to);
}

function moveRow(surface, from, to) {
    var rows = surface.sections;
    if (!rows[from]) {
        return false;
    }
    var row = rows.splice(from, 1)[0];
    rows.splice(clamp(to, 0, rows.length), 0, row);
    return true;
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
