const std = @import("std");

pub fn primes(buffer: []u32, limit: u32) []u32 {
    if (limit < 2) return &.{};

    var len: usize = 1;
    buffer[0] = 2;

    var n: u32 = 3;
    while (n <= limit) : (n += 2) {
        var i: usize = 1;
        while (i < len) : (i += 1) {
            if (n % buffer[i] == 0) break;
        } else {
            buffer[len] = n;
            len += 1;
        }
    }

    return buffer[0..len];
}
