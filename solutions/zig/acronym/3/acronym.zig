const std = @import("std");
const mem = std.mem;
const ascii = std.ascii;

pub fn abbreviate(allocator: mem.Allocator, words: []const u8) mem.Allocator.Error![]u8 {
    const buf = try allocator.alloc(u8, words.len);
    defer allocator.free(buf);

    var writer = std.Io.Writer.fixed(buf);

    var flag = true;
    for (words) |ch| {
        if (ascii.isWhitespace(ch) or ch == '-') {
            flag = true;
        } else if (flag and ascii.isAlphabetic(ch)) {
            writer.writeByte(ascii.toUpper(ch)) catch unreachable;
            flag = false;
        }
    }

    return try allocator.dupe(u8, writer.buffered());
}
