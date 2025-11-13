const std = @import("std");
const mem = std.mem;

pub const Point = struct {
    row: u16,
    column: u16,
};

pub fn saddlePoints(comptime m: usize, comptime n: usize, allocator: mem.Allocator, matrix: [m][n]i32) mem.Allocator.Error![]Point {
    if (m == 0 or n == 0) return &[0]Point{};

    var tallest: [m]i32 = [_]i32{std.math.minInt(i32)} ** m;
    var shortest: [n]i32 = [_]i32{std.math.maxInt(i32)} ** n;

    for (matrix, 0..) |row, i| {
        for (row, 0..) |tree, j| {
            if (tree > tallest[i]) tallest[i] = tree;
            if (tree < shortest[j]) shortest[j] = tree;
        }
    }

    var points = std.ArrayList(Point).empty;
    errdefer points.deinit(allocator);

    for (matrix, 0..) |row, i| {
        for (row, 0..) |tree, j| {
            if (tree == tallest[i] and tree == shortest[j]) {
                try points.append(allocator, .{ .row = @intCast(i + 1), .column = @intCast(j + 1) });
            }
        }
    }

    return points.toOwnedSlice(allocator);
}
