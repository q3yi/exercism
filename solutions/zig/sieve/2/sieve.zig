const std = @import("std");

pub fn primes(buffer: []u32, comptime limit: u32) []u32 {
    var bitmap = std.bit_set.StaticBitSet(limit + 1).initEmpty();
    bitmap.set(1);

    var len: usize = 0;
    for (1..limit + 1) |n| {
        if (bitmap.isSet(n)) continue;

        buffer[len] = @intCast(n);
        len += 1;

        var nx = n + n;
        while (nx <= limit) : (nx += n) {
            bitmap.set(nx);
        }
    }

    return buffer[0..len];
}
