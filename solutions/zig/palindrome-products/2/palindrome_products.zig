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
    var min_palindrome = max * max;
    for (min..max + 1) |m| {
        for (m..max + 1) |n| {
            const p = m * n;
            if (p > min_palindrome) break;
            if (isPalindrome(p)) min_palindrome = p;
        }
    }

    if (!isPalindrome(min_palindrome)) return null;

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(allocator);

    for (min..@min(@divTrunc(min_palindrome, min), max) + 1) |m| {
        const n = min_palindrome / m;
        if (min_palindrome % m == 0 and m <= n) try pairs.append(allocator, .{ .first = m, .second = n });
    }

    return .{ .value = min_palindrome, .factors = try pairs.toOwnedSlice(allocator) };
}

pub fn largest(allocator: mem.Allocator, min: u64, max: u64) mem.Allocator.Error!?Palindrome {
    var max_palindrome = min * min;

    var m = max;
    while (m >= min) : (m -= 1) {
        var n = m;
        while (n >= min) : (n -= 1) {
            const p = m * n;
            if (p < max_palindrome) break;
            if (isPalindrome(p)) max_palindrome = p;
        }
    }

    if (!isPalindrome(max_palindrome)) return null;

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(allocator);

    for (min..max + 1) |x| {
        const y = max_palindrome / x;
        if (y <= max and x <= y and x * y == max_palindrome) try pairs.append(allocator, .{ .first = x, .second = y });
    }

    return .{ .value = max_palindrome, .factors = try pairs.toOwnedSlice(allocator) };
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
