const std = @import("std");
const mem = std.mem;

/// Returns the counts of the words in `s`.
/// Caller owns the returned memory.
pub fn countWords(allocator: mem.Allocator, s: []const u8) !std.StringHashMap(u32) {
    var map = std.StringHashMap(u32).init(allocator);
    errdefer {
        var keys = map.keyIterator();
        while (keys.next()) |ptr| allocator.free(ptr.*);
        map.deinit();
    }

    var iter = std.mem.tokenizeAny(u8, s, " \n,.:!!&@$%^&");
    while (iter.next()) |word| {
        const trimed = std.mem.trim(u8, word, ".'");
        if (trimed.len == 0) continue;

        const lowercase = try std.ascii.allocLowerString(allocator, trimed);
        errdefer allocator.free(lowercase);

        const gop = try map.getOrPut(lowercase);
        if (gop.found_existing) {
            gop.value_ptr.* += 1;
            allocator.free(lowercase);
        } else {
            gop.value_ptr.* = 1;
        }
    }

    return map;
}
