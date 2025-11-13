const std = @import("std");
const mem = std.mem;
const fmt = std.fmt;

const StrList = std.ArrayList([]u8);

pub fn recite(allocator: mem.Allocator, words: []const []const u8) mem.Allocator.Error![][]u8 {
    if (words.len == 0) return &[_][]u8{};

    var proverb = try StrList.initCapacity(allocator, words.len);
    errdefer proverb.deinit(allocator);
    errdefer for (proverb.items) |line| {
        allocator.free(line);
    };

    for (words[1..], 0..) |word, i| {
        const str = try std.fmt.allocPrint(allocator, "For want of a {s} the {s} was lost.\n", .{ words[i], word });
        try proverb.append(allocator, str);
    }

    try proverb.append(
        allocator,
        try std.fmt.allocPrint(allocator, "And all for the want of a {s}.\n", .{words[0]}),
    );

    return proverb.toOwnedSlice(allocator);
}
