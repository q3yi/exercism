const std = @import("std");

pub const Classification = enum {
    deficient,
    perfect,
    abundant,
};

/// Asserts that `n` is nonzero.
pub fn classify(n: u64) Classification {
    std.debug.assert(n != 0);

    if (n == 1) return .deficient;

    var aliquot_sum: u64 = 0;
    for (1..n / 2 + 1) |x| {
        if (n % x == 0) aliquot_sum += x;
    }

    return if (aliquot_sum < n)
        .deficient
    else if (aliquot_sum > n)
        .abundant
    else
        .perfect;
}
