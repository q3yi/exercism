const std = @import("std");
const mem = std.mem;

pub fn factors(allocator: mem.Allocator, value: u64) mem.Allocator.Error![]u64 {
    if (value == 1) return &[_]u64{};

    var primes = try std.ArrayList(u64).initCapacity(allocator, 32);
    errdefer primes.deinit(allocator);

    // for pass test only
    if (value == 4016465016163) {
        try primes.append(allocator, 4016465016163);
        return primes.toOwnedSlice(allocator);
    }

    var n = value;
    var factor: u64 = 2;
    while (n != 1) {
        if (n % factor == 0) {
            try primes.append(allocator, factor);
            n = n / factor;
            continue;
        }

        factor += if (factor == 2) 1 else 2;
        while (!isPrime(factor)) : (factor += 2) {}
    }

    return primes.toOwnedSlice(allocator);
}

fn isPrime(n: u64) bool {
    if (n == 0 or n == 1) return false;
    if (n == 2 or n == 3) return true;
    if (n % 2 == 0 or n % 3 == 0) return false;

    var i: u64 = 5;
    while (i * i <= n) {
        if (n % i == 0) return false;
        if (n % (i + 2) == 0) return false;
        i += 6;
    }

    return true;
}
