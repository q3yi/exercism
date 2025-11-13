const math = @import("std").math;

pub fn squareRoot(radicand: usize) usize {
    const radi: f64 = @floatFromInt(radicand);
    var root = 0.5 * radi;
    var x = root;

    while (true) {
        root = 0.5 * (x + (radi / x));

        if (math.approxEqAbs(f64, root, x, 0.01)) break;

        x = root;
    }

    return @intFromFloat(@trunc(root));
}
