const std = @import("std");
const mem = std.mem;

pub fn transpose(allocator: mem.Allocator, lines: []const []const u8) mem.Allocator.Error![][]u8 {
    if (lines.len == 0) return &.{};

    var max_len: usize = 0;
    for (lines) |x| max_len = @max(max_len, x.len);

    var trans = try std.ArrayList([]u8).initCapacity(allocator, max_len);
    errdefer {
        for (trans.items) |x| allocator.free(x);
        trans.deinit(allocator);
    }

    for (0..max_len) |i| {
        var row_len: usize = lines.len;
        while (row_len > 0) : (row_len -= 1) {
            if (lines[row_len - 1].len > i) break;
        }

        var row = try allocator.alloc(u8, row_len);
        trans.appendAssumeCapacity(row);

        for (0..row_len) |j| {
            row[j] = if (lines[j].len > i) lines[j][i] else ' ';
        }
    }

    return try trans.toOwnedSlice(allocator);
}
