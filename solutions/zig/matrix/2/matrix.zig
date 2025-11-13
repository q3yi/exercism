const std = @import("std");
const mem = std.mem;

/// Returns the selected row of the matrix.
pub fn row(allocator: mem.Allocator, s: []const u8, index: i32) ![]i16 {
    return extractFrom(allocator, s, @intCast(index), 0);
}

/// Returns the selected column of the matrix.
pub fn column(allocator: mem.Allocator, s: []const u8, index: i32) ![]i16 {
    return extractFrom(allocator, s, 0, @intCast(index));
}

fn extractFrom(allocator: mem.Allocator, matrix: []const u8, row_num: usize, col_num: usize) ![]i16 {
    var nums = std.ArrayList(i16).empty;
    defer nums.deinit(allocator);

    var row_iter = mem.tokenizeScalar(u8, matrix, '\n');
    var cur_row: usize = 0;
    while (row_iter.next()) |line| {
        cur_row += 1;
        if (row_num != 0 and cur_row != row_num) continue;

        var col_iter = mem.tokenizeScalar(u8, line, ' ');
        var cur_col: usize = 0;
        while (col_iter.next()) |x| {
            cur_col += 1;
            if (col_num != 0 and cur_col != col_num) continue;

            const num = try std.fmt.parseInt(i16, x, 10);
            try nums.append(allocator, num);
        }
    }

    return nums.toOwnedSlice(allocator);
}
