const std = @import("std");
const mem = std.mem;

pub fn spiral(allocator: mem.Allocator, size: u16) mem.Allocator.Error![][]u16 {
    if (size == 0) return &.{};

    var matrix = try allocator.alloc([]u16, size);
    errdefer allocator.free(matrix);

    for (0..size) |i| {
        matrix[i] = allocator.alloc(u16, size) catch |e| {
            for (0..i) |j| allocator.free(matrix[j]);
            return e;
        };
    }

    var left: usize, var right: usize = .{ 0, size };
    var top: usize, var bottom: usize = .{ 0, size };

    var seq: u16 = 1;
    while (left < right and top < bottom) {
        var i = left;
        while (i < right) : (i += 1) {
            matrix[top][i] = seq;
            seq += 1;
        }
        top += 1;

        var j = top;
        while (j < bottom) : (j += 1) {
            matrix[j][right - 1] = seq;
            seq += 1;
        }
        right -= 1;

        var k = right;
        while (k > left) : (k -= 1) {
            matrix[bottom - 1][k - 1] = seq;
            seq += 1;
        }
        bottom -= 1;

        var m = bottom;
        while (m > top) : (m -= 1) {
            matrix[m - 1][left] = seq;
            seq += 1;
        }
        left += 1;
    }

    return matrix;
}
