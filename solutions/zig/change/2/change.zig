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

    const max: u64 = @intCast(target + 1);

    var dp = try allocator.alloc(u64, max);
    defer allocator.free(dp);

    dp[0] = 0;
    for (dp[1..]) |*x| x.* = max;
    for (1..dp.len) |x| {
        for (coins) |coin| {
            if (x >= coin and dp[x - coin] != max) {
                dp[x] = @min(dp[x], dp[x - coin] + 1);
            }
        }
    }

    if (dp[@intCast(target)] > target) return ChangeError.UnreachableTarget;

    var tgt: u64 = @intCast(target);
    const changes = try allocator.alloc(u64, dp[tgt]);

    for (changes) |*x| {
        for (coins) |coin| {
            if (coin <= tgt and dp[tgt - coin] != max and dp[tgt] == dp[tgt - coin] + 1) {
                tgt -= coin;
                x.* = coin;
                break;
            }
        }
    }

    return changes;
}
