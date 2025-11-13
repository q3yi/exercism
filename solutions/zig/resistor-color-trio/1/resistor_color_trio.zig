const std = @import("std");
const mem = std.mem;

pub const ColorBand = enum(usize) {
    black = 0,
    brown = 1,
    red = 2,
    orange = 3,
    yellow = 4,
    green = 5,
    blue = 6,
    violet = 7,
    grey = 8,
    white = 9,
};

const Units = enum(usize) {
    ohms = 0,
    kiloohms = 3,
    megaohms = 6,
    gigaohms = 9,
};

pub fn label(allocator: mem.Allocator, colors: []const ColorBand) mem.Allocator.Error![]u8 {
    const base: f64 = @floatFromInt(@intFromEnum(colors[0]) * 10 + @intFromEnum(colors[1]));

    const val3 = @intFromEnum(colors[2]);
    const unit: Units = switch (val3) {
        0...1 => .ohms,
        2 => if (base >= 10) .kiloohms else .ohms,
        3...4 => .kiloohms,
        5 => if (base >= 10) .megaohms else .kiloohms,
        6...7 => .megaohms,
        8 => if (base >= 10) .gigaohms else .megaohms,
        else => .gigaohms,
    };

    const exp: f64 = @floatFromInt(@as(isize, @intCast(val3)) - @as(isize, @intCast(@intFromEnum(unit))));
    const coef = base * std.math.pow(f64, 10, exp);

    if (std.math.approxEqAbs(f64, coef, @trunc(coef), 0.01)) {
        return try std.fmt.allocPrint(allocator, "{d} {s}", .{ coef, @tagName(unit) });
    }

    return try std.fmt.allocPrint(allocator, "{d:.1} {s}", .{ coef, @tagName(unit) });
}
