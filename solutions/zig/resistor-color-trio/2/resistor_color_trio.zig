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
    var num: f64 = @floatFromInt(@intFromEnum(colors[0]) * 10 + @intFromEnum(colors[1]));
    const exp = @intFromEnum(colors[2]);

    num *= std.math.pow(f64, 10, @floatFromInt(exp));

    const unit: Units = blk: {
        if (num > 1_000_000_000) {
            break :blk .gigaohms;
        } else if (num > 1_000_000) {
            break :blk .megaohms;
        } else if (num > 1_000) {
            break :blk .kiloohms;
        } else {
            break :blk .ohms;
        }
    };

    const coef: f64 = num / std.math.pow(f64, 10, @floatFromInt(@intFromEnum(unit)));

    if (std.math.approxEqAbs(f64, coef, @trunc(coef), 0.01)) {
        return try std.fmt.allocPrint(allocator, "{d} {s}", .{ coef, @tagName(unit) });
    }

    return try std.fmt.allocPrint(allocator, "{d:.1} {s}", .{ coef, @tagName(unit) });
}
