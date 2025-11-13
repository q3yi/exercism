const std = @import("std");
const mem = std.mem;

pub fn rows(allocator: mem.Allocator, letter: u8) mem.Allocator.Error![][]u8 {
    std.debug.assert(letter >= 'A');
    std.debug.assert(letter <= 'Z');

    const width: usize = (letter - 'A' + 1) * 2 - 1;
    const center: usize = width / 2;
    var diamand = try allocator.alloc([]u8, width);
    errdefer allocator.free(diamand);

    var idx: usize = 0;
    errdefer for (0..idx) |i| {
        allocator.free(diamand[i]);
    };

    while (idx < width) : (idx += 1) {
        diamand[idx] = try allocator.alloc(u8, width);
        for (diamand[idx]) |*e| e.* = ' ';
    }

    for (0..center + 1) |row| {
        const char = 'A' + @as(u8, @intCast(row));
        diamand[row][center - row] = char;
        diamand[row][center + row] = char;
        diamand[width - row - 1][center - row] = char;
        diamand[width - row - 1][center + row] = char;
    }

    return diamand;
}
