const std = @import("std");

pub const RecognitionError = error{
    InvalidRowCount,
    InvalidColumnCount,
};

pub fn convert(buffer: []u8, input: []const []const u8) RecognitionError![]u8 {
    if (input.len % 4 != 0) return RecognitionError.InvalidRowCount;

    for (input, 0..) |row, i| {
        if (row.len % 3 != 0) return RecognitionError.InvalidColumnCount;
        if (i != 0 and row.len != input[i - 1].len) return RecognitionError.InvalidColumnCount;
    }

    var nums = std.ArrayList(u8).initBuffer(buffer);
    var row: usize = 0;
    while (row < input.len) : (row += 4) {
        if (row != 0) nums.appendAssumeCapacity(',');

        var col: usize = 0;
        while (col < input[row].len) : (col += 3) {
            nums.appendAssumeCapacity(recongnise(input, row, col));
        }
    }

    return nums.items;
}

fn recongnise(input: []const []const u8, top: usize, left: usize) u8 {
    outter: for (0..10) |i| {
        for (0..3) |k| {
            if (!std.mem.eql(u8, digitals[k][i * 3 .. i * 3 + 3], input[top + k][left .. left + 3])) continue :outter;
        }
        return @as(u8, @truncate(i)) + '0';
    }

    return '?';
}

const digitals = [_][]const u8{
    " _     _  _     _  _  _  _  _ ",
    "| |  | _| _||_||_ |_   ||_||_|",
    "|_|  ||_  _|  | _||_|  ||_| _|",
    "                              ",
};
