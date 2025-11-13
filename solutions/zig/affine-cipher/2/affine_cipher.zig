const std = @import("std");
const mem = std.mem;

pub const AffineCipherError = error{NotCoprime};

/// Encodes `phrase` using the affine cipher. Caller owns the returned memory.
pub fn encode(allocator: mem.Allocator, phrase: []const u8, a: u8, b: u8) (mem.Allocator.Error || AffineCipherError)![]u8 {
    if (findGcd(a, 26) != 1) return AffineCipherError.NotCoprime;

    var buf = try std.ArrayList(u8).initCapacity(allocator, phrase.len + phrase.len / 5);
    defer buf.deinit(allocator);

    var group_count: usize = 0;
    for (phrase) |ch| {
        if (!std.ascii.isAlphanumeric(ch)) continue;

        if (group_count == 5) {
            try buf.append(allocator, ' ');
            group_count = 0;
        }

        switch (ch) {
            'a'...'z' => try buf.append(allocator, encrypt(ch - 'a', a, b) + 'a'),
            'A'...'Z' => try buf.append(allocator, encrypt(ch - 'A', a, b) + 'a'),
            '0'...'9' => try buf.append(allocator, ch),
            else => unreachable,
        }

        group_count += 1;
    }

    return try buf.toOwnedSlice(allocator);
}

inline fn encrypt(index: u32, a: u8, b: u8) u8 {
    return @truncate(@mod(a * index + b, 26));
}

/// Decodes `phrase` using the affine cipher. Caller owns the returned memory.
pub fn decode(allocator: mem.Allocator, phrase: []const u8, a: u8, b: u8) (mem.Allocator.Error || AffineCipherError)![]u8 {
    if (findGcd(a, 26) != 1) return AffineCipherError.NotCoprime;

    var mmi: i32 = 2;
    while (@mod(a * mmi, 26) != 1) : (mmi += 1) {}

    var buf = try std.ArrayList(u8).initCapacity(allocator, phrase.len);
    defer buf.deinit(allocator);

    for (phrase) |ch| {
        switch (ch) {
            'a'...'z' => try buf.append(allocator, 'a' + decrypt(@intCast(ch - 'a'), mmi, b)),
            'A'...'Z' => try buf.append(allocator, 'a' + decrypt(@intCast(ch - 'a'), mmi, b)),
            '0'...'9' => try buf.append(allocator, ch),
            else => {},
        }
    }

    return try buf.toOwnedSlice(allocator);
}

inline fn decrypt(index: i32, mmi: i32, b: u8) u8 {
    return @intCast(@mod(mmi * (index - b), 26));
}

fn findGcd(a: usize, b: usize) usize {
    var x, var y = if (a < b) .{ b, a } else .{ a, b };
    while (x % y != 0) {
        const tmp = x % y;
        x = y;
        y = tmp;
    }
    return y;
}
