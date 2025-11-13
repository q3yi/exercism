const std = @import("std");
const mem = std.mem;

pub const Signal = enum(u5) {
    wink = 0b00001,
    double_blink = 0b00010,
    close_your_eyes = 0b00100,
    jump = 0b01000,
};

pub fn calculateHandshake(allocator: mem.Allocator, number: u5) mem.Allocator.Error![]const Signal {
    var actions = try allocator.alloc(Signal, 4);
    defer allocator.free(actions);

    var len: usize = 0;
    for (std.enums.values(Signal)) |signal| {
        const mask = @intFromEnum(signal);
        if (number & mask == mask) {
            actions[len] = signal;
            len += 1;
        }
    }

    if (number & 0b10000 == 0b10000) std.mem.reverse(Signal, actions[0..len]);

    return try allocator.dupe(Signal, actions[0..len]);
}
