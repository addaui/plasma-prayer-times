.pragma library

// Traces the eight-point star made by two crossed squares.
function trace(ctx, x, y, radius) {
    var inner = radius * Math.cos(Math.PI / 4) / Math.cos(Math.PI / 8);
    ctx.beginPath();
    for (var i = 0; i < 16; i++) {
        var r = i % 2 === 0 ? radius : inner;
        var a = i * Math.PI / 8;
        if (i === 0) {
            ctx.moveTo(x + r * Math.cos(a), y + r * Math.sin(a));
        } else {
            ctx.lineTo(x + r * Math.cos(a), y + r * Math.sin(a));
        }
    }
    ctx.closePath();
}
