const std = @import("std");
const mem = std.mem;
const ascii = std.ascii;

pub fn abbreviate(allocator: mem.Allocator, words: []const u8) mem.Allocator.Error![]u8 {
    var abbr = try std.ArrayList(u8).initCapacity(allocator, words.len);
    defer abbr.deinit(allocator);

    var writer = abbr.fixedWriter();

    var flag = true;
    for (words) |ch| {
        if (ascii.isWhitespace(ch) or ch == '-') {
            flag = true;
        } else if (flag and ascii.isAlphabetic(ch)) {
            try writer.writeByte(ascii.toUpper(ch));
            flag = false;
        }
    }

    return abbr.toOwnedSlice(allocator);
}
