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
    outter: for (numbers, 0..) |code, i| {
        for (code, 0..) |row, k| {
            if (!std.mem.eql(u8, row, input[top + k][left .. left + 3])) continue :outter;
        }
        return @as(u8, @truncate(i)) + '0';
    }

    return '?';
}

const numbers = [_][4][]const u8{
    [4][]const u8{
        " _ ",
        "| |",
        "|_|",
        "   ",
    },
    [4][]const u8{
        "   ",
        "  |",
        "  |",
        "   ",
    },
    [4][]const u8{
        " _ ",
        " _|",
        "|_ ",
        "   ",
    },
    [4][]const u8{
        " _ ",
        " _|",
        " _|",
        "   ",
    },
    [4][]const u8{
        "   ",
        "|_|",
        "  |",
        "   ",
    },
    [4][]const u8{
        " _ ",
        "|_ ",
        " _|",
        "   ",
    },
    [4][]const u8{
        " _ ",
        "|_ ",
        "|_|",
        "   ",
    },
    [4][]const u8{
        " _ ",
        "  |",
        "  |",
        "   ",
    },
    [4][]const u8{
        " _ ",
        "|_|",
        "|_|",
        "   ",
    },
    [4][]const u8{
        " _ ",
        "|_|",
        " _|",
        "   ",
    },
};
