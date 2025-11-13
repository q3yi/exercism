const std = @import("std");
const mem = std.mem;

pub fn rows(allocator: mem.Allocator, count: usize) mem.Allocator.Error![][]u128 {
    if (count == 0) return &.{};

    var idx: usize = 0;
    var ret = try allocator.alloc([]u128, count);
    errdefer allocator.free(ret);
    errdefer for (0..idx) |r| allocator.free(ret[r]);

    while (idx < count) : (idx += 1) {
        ret[idx] = try allocator.alloc(u128, idx + 1);
        ret[idx][0] = 1;
        ret[idx][idx] = 1;
        if (idx <= 1) continue;
        for (1..idx) |i| {
            ret[idx][i] = ret[idx - 1][i - 1] + ret[idx - 1][i];
        }
    }

    return ret;
}
