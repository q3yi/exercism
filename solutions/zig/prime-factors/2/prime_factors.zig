const std = @import("std");
const mem = std.mem;

pub fn factors(allocator: mem.Allocator, value: u64) mem.Allocator.Error![]u64 {
    var primes = try std.ArrayList(u64).initCapacity(allocator, 32);
    errdefer primes.deinit(allocator);

    var n = value;
    var factor: u64 = 2;
    while (factor * factor <= n) : (factor += if (factor == 2) 1 else 2) {
        while (n % factor == 0) {
            try primes.append(allocator, factor);
            n = n / factor;
        }
    }

    if (n > 1) try primes.append(allocator, n);

    return primes.toOwnedSlice(allocator);
}
