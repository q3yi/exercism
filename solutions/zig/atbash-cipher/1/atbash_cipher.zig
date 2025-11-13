const std = @import("std");
const mem = std.mem;

/// Encodes `s` using the Atbash cipher. Caller owns the returned memory.
pub fn encode(allocator: mem.Allocator, s: []const u8) mem.Allocator.Error![]u8 {
    var crypted = try allocator.alloc(u8, s.len * 2);
    defer allocator.free(crypted);

    var len: usize = 0;
    var group: usize = 0;
    for (s) |ch| {
        if (transform(ch)) |en| {
            crypted[len] = en;
            len += 1;
            group += 1;
        }

        if (group == 5) {
            crypted[len] = ' ';
            len += 1;
            group = 0;
        }
    }

    if (crypted[len - 1] == ' ') len -= 1;

    return try allocator.dupe(u8, crypted[0..len]);
}

/// Decodes `s` using the Atbash cipher. Caller owns the returned memory.
pub fn decode(allocator: mem.Allocator, s: []const u8) mem.Allocator.Error![]u8 {
    var decrypted = try allocator.alloc(u8, s.len);
    defer allocator.free(decrypted);

    var len: usize = 0;
    for (s) |ch| {
        if (ch == ' ') continue;

        if (transform(ch)) |de| {
            decrypted[len] = de;
            len += 1;
        }
    }

    return try allocator.dupe(u8, decrypted[0..len]);
}

fn transform(s: u8) ?u8 {
    return switch (s) {
        'a'...'z' => 25 - (s - 'a') + 'a',
        'A'...'Z' => 25 - (s - 'A') + 'a',
        '0'...'9' => s,
        else => null,
    };
}
