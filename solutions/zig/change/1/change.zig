const std = @import("std");
const mem = std.mem;

pub const ChangeError = error{
    NegativeTarget,
    UnreachableTarget,
};

pub fn findFewestCoins(
    allocator: mem.Allocator,
    coins: []const u64,
    target: i64,
) (mem.Allocator.Error || ChangeError)![]u64 {
    if (target < 0) return ChangeError.NegativeTarget;

    var ret: ?[]u64 = null;
    var len = coins.len;
    while (len > 1) : (len -= 1) {
        var changes = std.ArrayList(u64).empty;
        defer changes.deinit(allocator);
        if (!try greedy(allocator, &changes, coins[0..len], target)) continue;

        if (ret) |r| {
            if (r.len < changes.items.len) continue;
            allocator.free(r);
            ret = try changes.toOwnedSlice(allocator);
        } else {
            ret = try changes.toOwnedSlice(allocator);
        }
    }

    if (ret) |r| {
        mem.reverse(u64, r);
        return r;
    }

    return ChangeError.UnreachableTarget;
}

fn greedy(
    allocator: mem.Allocator,
    changes: *std.ArrayList(u64),
    coins: []const u64,
    target: i64,
) mem.Allocator.Error!bool {
    if (target == 0) return true;

    var iter = mem.reverseIterator(coins);
    while (iter.next()) |coin| {
        if (target < coin) continue;

        try changes.append(allocator, coin);
        if (try greedy(allocator, changes, coins, target - @as(i64, @intCast(coin)))) return true;
        _ = changes.pop();
    }

    return false;
}
