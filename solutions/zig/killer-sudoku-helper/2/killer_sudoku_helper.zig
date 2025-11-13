const std = @import("std");

pub fn combinations(buffer: []u9, sum: usize, size: usize, exclude: u9) []const u9 {
    var l = std.ArrayList(u9).initBuffer(buffer);
    backtracking(&l, 0, 1, sum, size, exclude);
    return l.items;
}

fn backtracking(lst: *std.ArrayList(u9), bitset: u9, n: u4, target: usize, limit: usize, mask: u9) void {
    if (n > 9 or n > target or limit == 0) return;

    if (n == target and limit == 1) {
        const x = bitset | @as(u9, 1) << (n - 1);
        if (x & mask != 0) return;

        lst.appendAssumeCapacity(x);
        return;
    }

    backtracking(lst, bitset, n + 1, target, limit, mask);
    backtracking(lst, bitset | @as(u9, 1) << (n - 1), n + 1, target - n, limit - 1, mask);
}
