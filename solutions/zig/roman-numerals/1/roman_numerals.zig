const std = @import("std");
const mem = std.mem;

pub fn toRoman(allocator: mem.Allocator, arabicNumeral: i16) mem.Allocator.Error![]u8 {
    var roman = std.ArrayList(u8).empty;
    defer roman.deinit(allocator);

    var num = arabicNumeral;
    while (num > 0) {
        switch (num) {
            1...3 => {
                num -= 1;
                try roman.append(allocator, 'I');
            },
            4 => {
                num -= 4;
                try roman.appendSlice(allocator, "IV");
            },
            5...8 => {
                num -= 5;
                try roman.append(allocator, 'V');
            },
            9 => {
                num -= 9;
                try roman.appendSlice(allocator, "IX");
            },
            10...39 => {
                num -= 10;
                try roman.append(allocator, 'X');
            },
            40...49 => {
                num -= 40;
                try roman.appendSlice(allocator, "XL");
            },
            50...89 => {
                num -= 50;
                try roman.append(allocator, 'L');
            },
            90...99 => {
                num -= 90;
                try roman.appendSlice(allocator, "XC");
            },
            100...399 => {
                num -= 100;
                try roman.append(allocator, 'C');
            },
            400...499 => {
                num -= 400;
                try roman.appendSlice(allocator, "CD");
            },
            500...899 => {
                num -= 500;
                try roman.append(allocator, 'D');
            },
            900...999 => {
                num -= 900;
                try roman.appendSlice(allocator, "CM");
            },
            else => {
                num -= 1000;
                try roman.append(allocator, 'M');
            },
        }
    }

    return try roman.toOwnedSlice(allocator);
}
