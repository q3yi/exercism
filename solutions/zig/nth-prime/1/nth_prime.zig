const std = @import("std");
const mem = std.mem;

pub fn prime(allocator: mem.Allocator, number: usize) !usize {
    std.debug.assert(number > 0);

    var primes = try std.ArrayList(usize).initCapacity(allocator, number);
    defer primes.deinit(allocator);

    try primes.append(allocator, 2);

    var next: usize = 3;
    while (primes.items.len < number) {
        for (primes.items) |n| {
            if (next % n == 0) break;
        } else {
            try primes.append(allocator, next);
        }
        next += 2;
    }

    return primes.pop().?;
}
