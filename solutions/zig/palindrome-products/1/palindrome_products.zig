const std = @import("std");
const mem = std.mem;

pub const Pair = struct {
    first: u64,
    second: u64,
};

pub const Palindrome = struct {
    value: u64,
    factors: []Pair,
};

pub fn smallest(allocator: mem.Allocator, min: u64, max: u64) mem.Allocator.Error!?Palindrome {
    return findParis(allocator, min, max, .ascending);
}

pub fn largest(allocator: mem.Allocator, min: u64, max: u64) mem.Allocator.Error!?Palindrome {
    return findParis(allocator, min, max, .descending);
}

fn findParis(allocator: mem.Allocator, min: u64, max: u64, order: PalindromeGenerator.Order) mem.Allocator.Error!?Palindrome {
    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(allocator);

    var generator: PalindromeGenerator = .init(min * min, max * max, order);

    var palindrome: ?u64 = null;
    while (generator.next()) |p| {
        if (palindrome != null) break;
        const start = @max(@divTrunc(p, max), min);
        const end = @min(@divTrunc(p, min), max) + 1;

        // std.debug.print("start: {d}, end: {d}, p: {d}\n", .{ start, end, p });

        for (start..end) |m| {
            if (p % m != 0) continue;
            const n = @divExact(p, m);
            if (n < m) break;
            if (n > max) continue;

            palindrome = p;
            try pairs.append(allocator, .{ .first = m, .second = n });
        }
    }

    if (palindrome) |p| {
        return .{ .value = p, .factors = try pairs.toOwnedSlice(allocator) };
    }

    return null;
}

const PalindromeGenerator = struct {
    min: u64,
    max: u64,
    order: Order,

    const Order = enum { ascending, descending };
    const Self = @This();

    pub fn init(min: u64, max: u64, order: Order) Self {
        std.debug.assert(max >= min);
        return .{ .min = min, .max = max, .order = order };
    }

    pub fn next(self: *Self) ?u64 {
        return switch (self.order) {
            .ascending => self.findMin(),
            .descending => self.findMax(),
        };
    }

    fn findMax(self: *Self) ?u64 {
        while (self.max >= self.min) {
            defer self.max -|= 1;
            if (isPalindrome(self.max)) return self.max;
        }
        return null;
    }

    fn findMin(self: *Self) ?u64 {
        while (self.min <= self.max) {
            defer self.min +|= 1;
            if (isPalindrome(self.min)) return self.min;
        }
        return null;
    }

    fn isPalindrome(num: u64) bool {
        if (num % 10 == 0 and num != 0) return false;

        var upper = num;
        var reversed_half: u64 = 0;
        while (upper > reversed_half) {
            reversed_half = reversed_half * 10 + upper % 10;
            upper = @divTrunc(upper, 10);
        }

        return upper == reversed_half or @divTrunc(reversed_half, 10) == upper;
    }
};
