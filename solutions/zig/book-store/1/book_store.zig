const std = @import("std");

pub fn total(basket: []const u32) u32 {
    var counts: [5]u32 = [_]u32{0} ** 5;
    for (basket) |x| counts[x - 1] += 1;
    return helper(&counts);
}

fn helper(counts: []const u32) u32 {
    var sorted: [5]u32 = undefined;
    @memcpy(&sorted, counts);
    std.mem.sort(u32, &sorted, {}, comptime std.sort.asc(u32));

    var min_total: u32 = 0;
    var above_zero: u32 = 0;
    for (sorted) |x| {
        min_total += x * 800;
        above_zero += if (x > 0) 1 else 0;
    }

    if (above_zero == 0) return 0;

    if (above_zero >= 5) {
        var next = sorted;
        for (0..5) |i| next[i] -= 1;
        min_total = @min(min_total, 5 * 600 + helper(&next));
    }

    if (above_zero >= 4) {
        var next = sorted;
        for (1..5) |i| next[i] -= 1;
        min_total = @min(min_total, 4 * 640 + helper(&next));
    }

    if (above_zero >= 3) {
        var next = sorted;
        for (2..5) |i| next[i] -= 1;
        min_total = @min(min_total, 3 * 720 + helper(&next));
    }

    if (above_zero >= 2) {
        var next = sorted;
        for (3..5) |i| next[i] -= 1;
        min_total = @min(min_total, 2 * 760 + helper(&next));
    }

    if (above_zero >= 1) {
        sorted[4] -= 1;
        min_total = @min(min_total, 800 + helper(&sorted));
    }

    return min_total;
}
