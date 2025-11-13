const std = @import("std");
const mem = std.mem;

pub fn transpose(allocator: mem.Allocator, lines: []const []const u8) mem.Allocator.Error![][]u8 {
    if (lines.len == 0) return &.{};

    var max_len: usize = 0;
    for (lines) |x| max_len = @max(max_len, x.len);

    var row_lens = try allocator.alloc(usize, max_len);
    defer allocator.free(row_lens);

    for (0..max_len) |i| {
        for (0..lines.len) |j| {
            if (lines[lines.len - j - 1].len > i) {
                row_lens[i] = lines.len - j;
                break;
            }
        }
    }

    var trans = try std.ArrayList([]u8).initCapacity(allocator, max_len);
    errdefer {
        for (trans.items) |x| allocator.free(x);
        trans.deinit(allocator);
    }

    for (0..max_len) |i| {
        var row = try allocator.alloc(u8, row_lens[i]);
        trans.appendAssumeCapacity(row);

        for (0..row_lens[i]) |j| {
            row[j] = if (lines[j].len > i) lines[j][i] else ' ';
        }
    }

    return try trans.toOwnedSlice(allocator);
}
