const std = @import("std");
const mem = std.mem;

/// Encodes `msg` using the rail fence cipher. Caller owns the returned memory.
pub fn encode(allocator: mem.Allocator, msg: []const u8, rails: u3) mem.Allocator.Error![]u8 {
    if (msg.len == 0) return &.{};

    var offsets = try railwayOffsets(allocator, rails, msg.len);
    defer allocator.free(offsets);

    var encoded = try allocator.alloc(u8, msg.len);
    errdefer allocator.free(encoded);

    var i: usize = 0;
    var topdown = true;
    for (msg) |ch| {
        encoded[offsets[i]] = ch;
        offsets[i] += 1;
        if (i + 1 == rails) topdown = false;
        if (i == 0) topdown = true;
        i = if (topdown) i + 1 else i - 1;
    }

    return encoded;
}

/// Decodes `msg` using the rail fence cipher. Caller owns the returned memory.
pub fn decode(allocator: mem.Allocator, msg: []const u8, rails: u3) mem.Allocator.Error![]u8 {
    if (msg.len == 0) return &.{};

    var offsets = try railwayOffsets(allocator, rails, msg.len);
    defer allocator.free(offsets);

    var decoded = try allocator.alloc(u8, msg.len);
    errdefer allocator.free(decoded);

    var i: usize = 0;
    var topdown = true;
    for (0..msg.len) |j| {
        decoded[j] = msg[offsets[i]];
        offsets[i] += 1;
        if (i + 1 == rails) topdown = false;
        if (i == 0) topdown = true;
        i = if (topdown) i + 1 else i - 1;
    }

    return decoded;
}

fn railwayOffsets(allocator: mem.Allocator, rails: u3, message_len: usize) mem.Allocator.Error![]usize {
    var offsets = try allocator.alloc(usize, rails + 1);
    errdefer allocator.free(offsets);
    @memset(offsets, 0);
    {
        var i: usize = 1;
        var topdown = true;
        for (0..message_len) |_| {
            offsets[i] += 1;
            if (i == rails) topdown = false;
            if (i == 1) topdown = true;
            i = if (topdown) i + 1 else i - 1;
        }
    }

    for (1..rails) |i| {
        offsets[i] += offsets[i - 1];
    }

    offsets[0] = 0;

    return offsets;
}
