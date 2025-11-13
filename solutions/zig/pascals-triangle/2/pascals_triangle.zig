const std = @import("std");
const mem = std.mem;

pub fn rows(allocator: mem.Allocator, count: usize) mem.Allocator.Error![][]u128 {
    if (count == 0) return &.{};

    var allocated: usize = 0;
    var ret = try allocator.alloc([]u128, count);
    errdefer {
        for (0..allocated) |i| allocator.free(ret[i]);
        allocator.free(ret);
    }

    for (0..count) |i| {
        const row = try allocator.alloc(u128, i + 1);
        ret[allocated] = row;
        allocated += 1;

        row[0] = 1;
        row[i] = 1;
        if (i <= 1) continue;

        const prev_row = ret[i - 1];
        for (1..i) |col| {
            row[col] = prev_row[col - 1] + prev_row[col];
        }
    }

    return ret;
}
