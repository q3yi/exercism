const std = @import("std");
const mem = std.mem;

pub const SayError = error{
    OutOfRange,
};

pub fn say(allocator: mem.Allocator, number: i41) (mem.Allocator.Error || SayError)![]u8 {
    if (number < 0 or number >= 1e12) return SayError.OutOfRange;

    var buf: std.Io.Writer.Allocating = .init(allocator);
    defer buf.deinit();

    read(&buf.writer, @intCast(number)) catch return mem.Allocator.Error.OutOfMemory;

    return buf.toOwnedSlice();
}

fn read(writer: *std.Io.Writer, number: u64) !void {
    switch (number) {
        0...19 => {
            try writer.writeAll(speacial_numbers[number]);
        },
        20...99 => {
            try writer.writeAll(tens_digits[number / 10]);
            const remains = number % 10;
            if (remains != 0) {
                try writer.writeByte('-');
                try writer.writeAll(speacial_numbers[remains]);
            }
        },
        100...999 => {
            const hundreds = number / 100;
            const remains = number % 100;
            try read(writer, hundreds);
            try writer.writeAll(" hundred");
            if (remains != 0) {
                try writer.writeByte(' ');
                try read(writer, remains);
            }
        },
        1000...999_999 => {
            const thousands = number / 1000;
            const remains = number % 1000;
            try read(writer, thousands);
            try writer.writeAll(" thousand");
            if (remains != 0) {
                try writer.writeByte(' ');
                try read(writer, remains);
            }
        },
        1e6...999_999_999 => {
            const millons = number / 1_000_000;
            const remains = number % 1_000_000;
            try read(writer, millons);
            try writer.writeAll(" million");
            if (remains != 0) {
                try writer.writeByte(' ');
                try read(writer, remains);
            }
        },
        else => {
            const billons = number / 1_000_000_000;
            const remains = number % 1_000_000_000;
            try read(writer, billons);
            try writer.writeAll(" billion");
            if (remains != 0) {
                try writer.writeByte(' ');
                try read(writer, remains);
            }
        },
    }
}

const speacial_numbers = [_][]const u8{
    "zero",
    "one",
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
    "ten",
    "eleven",
    "twelve",
    "thirteen",
    "fourteen",
    "fifteen",
    "sixteen",
    "seventeen",
    "eighteen",
    "nineteen",
};

const tens_digits = [_][]const u8{
    "",
    "ten",
    "twenty",
    "thirty",
    "forty",
    "fifty",
    "sixty",
    "seventy",
    "eighty",
    "ninety",
};
