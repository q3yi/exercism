const std = @import("std");
const mem = std.mem;
const ascii = std.ascii;

/// Encodes `plaintext` using the square code. Caller owns the returned memory.
pub fn ciphertext(allocator: mem.Allocator, plaintext: []const u8) mem.Allocator.Error![]u8 {
    var total_chars: usize = 0;
    for (plaintext) |ch| {
        if (ascii.isAlphabetic(ch) or ascii.isAlphanumeric(ch)) total_chars += 1;
    }

    if (total_chars == 0) return "";

    const col: usize = @intFromFloat(@round(std.math.sqrt(@as(f64, @floatFromInt(total_chars)))));
    const row = if (col * col >= total_chars) col else col + 1;

    var encrypted = try allocator.alloc(u8, (col + 1) * row - 1);
    for (encrypted) |*e| {
        e.* = ' ';
    }

    var col_idx: usize = 0;
    var row_idx: usize = 0;
    for (plaintext) |ch| {
        if (!ascii.isAlphabetic(ch) and !ascii.isAlphanumeric(ch)) continue;

        const idx = row_idx * (col + 1) + col_idx;
        encrypted[idx] = ascii.toLower(ch);

        row_idx = (row_idx + 1) % row;
        if (row_idx == 0) col_idx += 1;
    }

    return encrypted;
}
