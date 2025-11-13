const math = @import("std").math;

pub fn isPangram(str: []const u8) bool {
    var bitset: u26 = 0;
    for (str) |ch| {
        bitset |= @as(u26, 1) << @intCast(switch (ch) {
            'A'...'Z' => ch - 'A',
            'a'...'z' => ch - 'a',
            else => continue,
        });
    }

    return bitset == math.maxInt(u26);
}
