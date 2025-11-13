const std = @import("std");
const mem = std.mem;

/// Returns the selected row of the matrix.
pub fn row(allocator: mem.Allocator, s: []const u8, index: i32) ![]i16 {
    var matrix = try parseMatrix(allocator, s);
    defer matrix.deinit(allocator);
    defer for (matrix.items) |*x| x.deinit(allocator);

    return matrix.items[@intCast(index - 1)].toOwnedSlice(allocator);
}

/// Returns the selected column of the matrix.
pub fn column(allocator: mem.Allocator, s: []const u8, index: i32) ![]i16 {
    var matrix = try parseMatrix(allocator, s);
    defer matrix.deinit(allocator);
    defer for (matrix.items) |*x| x.deinit(allocator);

    var cols = try allocator.alloc(i16, matrix.items.len);
    errdefer allocator.free(cols);

    const idx: usize = @intCast(index - 1);
    for (matrix.items, 0..) |r, i| {
        cols[i] = r.items[idx];
    }

    return cols;
}

const I16List = std.ArrayList(i16);

fn parseMatrix(allocator: mem.Allocator, s: []const u8) !std.ArrayList(I16List) {
    var matrix = std.ArrayList(I16List).empty;
    errdefer matrix.deinit(allocator);
    errdefer for (matrix.items) |*x| x.deinit(allocator);

    var row_iter = mem.tokenizeScalar(u8, s, '\n');
    while (row_iter.next()) |r| {
        var nums = std.ArrayList(i16).empty;

        var col_iter = mem.tokenizeScalar(u8, r, ' ');
        while (col_iter.next()) |x| {
            const num = try std.fmt.parseInt(i16, x, 10);
            try nums.append(allocator, num);
        }

        try matrix.append(allocator, nums);
    }

    return matrix;
}
