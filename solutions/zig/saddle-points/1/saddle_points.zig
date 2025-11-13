const std = @import("std");
const mem = std.mem;

pub const Point = struct {
    row: u16,
    column: u16,
};

pub fn saddlePoints(comptime m: usize, comptime n: usize, allocator: mem.Allocator, matrix: [m][n]i32) mem.Allocator.Error![]Point {
    var max_cols: [m]std.StaticBitSet(n) = undefined;
    for (&max_cols) |*x| x.* = .initEmpty();

    for (matrix, 0..) |row, i| {
        if (row.len == 0) continue;
        const max = mem.max(i32, &row);
        for (row, 0..) |v, j| {
            if (v == max) max_cols[i].set(j);
        }
    }

    var points = std.ArrayList(Point).empty;
    errdefer points.deinit(allocator);

    for (0..n) |col| {
        var min: i32 = std.math.maxInt(i32);
        for (0..m) |row| {
            if (matrix[row][col] < min) min = matrix[row][col];
        }

        for (0..m) |row| {
            if (matrix[row][col] != min) continue;

            if (max_cols[row].isSet(col)) try points.append(allocator, .{ .row = @intCast(row + 1), .column = @intCast(col + 1) });
        }
    }

    return points.toOwnedSlice(allocator);
}
