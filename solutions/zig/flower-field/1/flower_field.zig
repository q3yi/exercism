const std = @import("std");
const mem = std.mem;

pub fn annotate(allocator: mem.Allocator, garden: []const []const u8) mem.Allocator.Error![][]u8 {
    var gd = try std.ArrayList([]u8).initCapacity(allocator, garden.len);
    errdefer {
        for (gd.items) |x| allocator.free(x);
        gd.deinit(allocator);
    }

    for (0..garden.len) |x| {
        var row = try allocator.alloc(u8, garden[x].len);
        @memset(row, ' ');

        for (0..row.len) |y| {
            if (garden[x][y] == '*') {
                row[y] = '*';
                continue;
            }

            var flowers: u8 = 0;
            for (offsets) |offset| {
                const xx = @as(isize, @intCast(x)) + offset[0];
                const yy = @as(isize, @intCast(y)) + offset[1];

                if (xx < 0 or xx >= garden.len) continue;
                if (yy < 0 or yy >= garden[@intCast(xx)].len) continue;

                if (garden[@intCast(xx)][@intCast(yy)] == '*') flowers += 1;
            }

            row[y] = if (flowers != 0) '0' + flowers else ' ';
        }

        gd.appendAssumeCapacity(row);
    }

    return gd.toOwnedSlice(allocator);
}

const offsets = [_][2]isize{ .{ -1, -1 }, .{ 0, -1 }, .{ 1, -1 }, .{ -1, 0 }, .{ 1, 0 }, .{ -1, 1 }, .{ 0, 1 }, .{ 1, 1 } };
