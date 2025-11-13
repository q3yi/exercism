const std = @import("std");
const mem = std.mem;

pub fn abbreviate(allocator: mem.Allocator, words: []const u8) mem.Allocator.Error![]u8 {
    var arr = std.ArrayList(u8).init(allocator);
    defer arr.deinit();

    var flag = true;
    for (words) |ch| {
        if (std.ascii.isWhitespace(ch) or ch == '-') {
            flag = true;
        } else if (flag and std.ascii.isAlphabetic(ch)) {
            try arr.append(std.ascii.toUpper(ch));
            flag = false;
        }
    }

    return try allocator.dupe(u8, arr.items);
}
