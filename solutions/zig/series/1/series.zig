const std = @import("std");
const mem = std.mem;

pub fn slices(comptime slice_length: usize, allocator: mem.Allocator, series: []const u8) mem.Allocator.Error![][slice_length]u8 {
    comptime {
        std.debug.assert(slice_length > 0);
    }

    if (slice_length > series.len) return &.{};

    var s = try allocator.alloc([slice_length]u8, series.len - slice_length + 1);
    var iter = mem.window(u8, series, slice_length, 1);
    var i: usize = 0;
    while (iter.next()) |win| {
        s[i] = win[0..slice_length].*;
        i += 1;
    }

    return s;
}
