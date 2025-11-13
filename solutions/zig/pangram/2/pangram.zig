const std = @import("std");

pub fn isPangram(str: []const u8) bool {
    var bitset = std.bit_set.IntegerBitSet(26).initEmpty();
    for (str) |ch| {
        bitset.set(switch (ch) {
            'A'...'Z' => ch - 'A',
            'a'...'z' => ch - 'a',
            else => continue,
        });
    }

    return bitset.count() == 26;
}
