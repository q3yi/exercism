const std = @import("std");
const mem = std.mem;

pub const AffineCipherError = error{
    NotCoprime,
};

/// Encodes `phrase` using the affine cipher. Caller owns the returned memory.
pub fn encode(allocator: mem.Allocator, phrase: []const u8, a: u8, b: u8) (mem.Allocator.Error || AffineCipherError)![]u8 {
    if (findGcd(a, 26) != 1) return AffineCipherError.NotCoprime;

    const buf = try allocator.alloc(u8, phrase.len + (phrase.len / 5));
    defer allocator.free(buf);

    const a1 = @as(usize, a);
    const b1 = @as(usize, b);
    var group_count: usize = 0;
    var writer = std.Io.Writer.fixed(buf);
    for (phrase) |ch| {
        if (!std.ascii.isAlphanumeric(ch)) continue;

        if (group_count == 5) {
            writer.writeByte(' ') catch unreachable;
            group_count = 0;
        }

        switch (ch) {
            'a'...'z' => writer.writeByte('a' + @as(u8, @truncate(@rem(a1 * (ch - 'a') + b1, 26)))) catch unreachable,
            'A'...'Z' => writer.writeByte('a' + @as(u8, @truncate(@rem(a1 * (ch - 'A') + b1, 26)))) catch unreachable,
            '0'...'9' => writer.writeByte(ch) catch unreachable,
            else => unreachable,
        }

        group_count += 1;
    }

    return try allocator.dupe(u8, writer.buffered());
}

/// Decodes `phrase` using the affine cipher. Caller owns the returned memory.
pub fn decode(allocator: mem.Allocator, phrase: []const u8, a: u8, b: u8) (mem.Allocator.Error || AffineCipherError)![]u8 {
    if (findGcd(a, 26) != 1) return AffineCipherError.NotCoprime;

    var mmi: isize = 2;
    while (@mod(a * mmi, 26) != 1) : (mmi += 1) {}

    const buf = try allocator.alloc(u8, phrase.len);
    defer allocator.free(buf);

    const b1: isize = @intCast(b);
    var writer = std.Io.Writer.fixed(buf);
    for (phrase) |ch| {
        switch (ch) {
            'a'...'z' => writer.writeByte('a' + @as(u8, @intCast(@mod(mmi * (ch - 'a' - b1), 26)))) catch unreachable,
            'A'...'Z' => writer.writeByte('a' + @as(u8, @intCast(@mod(mmi * (ch - 'a' - b1), 26)))) catch unreachable,
            '0'...'9' => writer.writeByte(ch) catch unreachable,
            else => {},
        }
    }

    return try allocator.dupe(u8, writer.buffered());
}

fn findGcd(a: usize, b: usize) usize {
    if (a < b) return findGcd(b, a);

    var x = a;
    var y = b;
    while (x % y != 0) {
        const tmp = x % y;
        x = y;
        y = tmp;
    }

    return y;
}
