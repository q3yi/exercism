const std = @import("std");
const mem = std.mem;

pub const Signal = enum(u5) {
    wink = 1,
    double_blink = 1 << 1,
    close_your_eyes = 1 << 2,
    jump = 1 << 3,
};

const signal_values = std.enums.values(Signal);

pub fn calculateHandshake(allocator: mem.Allocator, number: u5) mem.Allocator.Error![]const Signal {
    var actions = try allocator.alloc(Signal, 4);
    defer allocator.free(actions);

    var len: usize = 0;
    inline for (signal_values) |signal| {
        const mask = @intFromEnum(signal);
        if (number & mask == mask) {
            actions[len] = signal;
            len += 1;
        }
    }

    if (number & 0x10 == 0x10) std.mem.reverse(Signal, actions[0..len]);

    return try allocator.dupe(Signal, actions[0..len]);
}
