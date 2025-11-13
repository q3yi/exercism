const std = @import("std");
const mem = std.mem;

pub const Triplet = struct {
    a: usize,
    b: usize,
    c: usize,

    pub fn init(a: usize, b: usize, c: usize) Triplet {
        return .{ .a = a, .b = b, .c = c };
    }
};

pub fn tripletsWithSum(allocator: mem.Allocator, n: usize) mem.Allocator.Error![]Triplet {
    var triplets: std.ArrayList(Triplet) = .empty;
    errdefer triplets.deinit(allocator);

    for (1..n / 3) |a| {
        const numerator = n * (n / 2 - a);
        const denominator = n - a;

        if (numerator % denominator != 0) continue;

        const b = numerator / denominator;
        if (b < a) continue;

        const c = n - a - b;
        if (c < b) continue;

        try triplets.append(allocator, .{ .a = a, .b = b, .c = c });
    }

    return triplets.toOwnedSlice(allocator);
}
