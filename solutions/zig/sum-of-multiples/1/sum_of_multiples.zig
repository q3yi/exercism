const std = @import("std");
const mem = std.mem;

pub fn sum(allocator: mem.Allocator, factors: []const u32, limit: u32) !u64 {
    if (limit == 0) return 0;

    var set = std.AutoHashMap(u32, void).init(allocator);
    defer set.deinit();

    var total: u64 = 0;
    for (factors) |factor| {
        if (factor == 0) continue;

        var exp = factor;
        while (exp < limit) : (exp += factor) {
            if (set.contains(exp)) continue;

            try set.put(exp, undefined);
            total += @as(u64, exp);
        }
    }

    return total;
}
