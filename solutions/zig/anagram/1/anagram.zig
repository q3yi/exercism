const std = @import("std");
const mem = std.mem;
const ascii = std.ascii;

/// Returns the set of strings in `candidates` that are anagrams of `word`.
/// Caller owns the returned memory.
pub fn detectAnagrams(
    allocator: mem.Allocator,
    word: []const u8,
    candidates: []const []const u8,
) !std.BufSet {
    var sorted: []u8 = try allocator.alloc(u8, word.len);
    defer allocator.free(sorted);

    var temp: []u8 = try allocator.alloc(u8, word.len);
    defer allocator.free(temp);

    const asc = std.sort.asc(u8);

    sorted = ascii.lowerString(sorted, word);
    mem.sort(u8, sorted, {}, asc);

    var bs = std.BufSet.init(allocator);
    errdefer bs.deinit();

    for (candidates) |candidate| {
        if (candidate.len != word.len or ascii.eqlIgnoreCase(word, candidate)) continue;

        temp = std.ascii.lowerString(temp, candidate);
        mem.sort(u8, temp, {}, asc);

        if (mem.eql(u8, sorted, temp)) try bs.insert(candidate);
    }

    return bs;
}
