const std = @import("std");
const mem = std.mem;

pub fn rotate(allocator: mem.Allocator, text: []const u8, shiftKey: u5) mem.Allocator.Error![]u8 {
    if (text.len == 0) return &.{};

    const rotated = try allocator.alloc(u8, text.len);
    errdefer allocator.free(rotated);

    for (text, rotated) |o, *e| {
        e.* = switch (o) {
            'a'...'z' => 'a' + (o + shiftKey - 'a') % 26,
            'A'...'Z' => 'A' + (o + shiftKey - 'A') % 26,
            else => o,
        };
    }

    return rotated;
}
