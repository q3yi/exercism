const std = @import("std");
const mem = std.mem;

pub fn toRoman(allocator: mem.Allocator, arabicNumeral: i16) mem.Allocator.Error![]u8 {
    var roman = std.ArrayList(u8).empty;
    defer roman.deinit(allocator);

    loop: switch (arabicNumeral) {
        0 => break :loop,
        1...3 => |x| {
            try roman.append(allocator, 'I');
            continue :loop x - 1;
        },
        4 => |x| {
            try roman.appendSlice(allocator, "IV");
            continue :loop x - 4;
        },
        5...8 => |x| {
            try roman.append(allocator, 'V');
            continue :loop x - 5;
        },
        9 => |x| {
            try roman.appendSlice(allocator, "IX");
            continue :loop x - 9;
        },
        10...39 => |x| {
            try roman.append(allocator, 'X');
            continue :loop x - 10;
        },
        40...49 => |x| {
            try roman.appendSlice(allocator, "XL");
            continue :loop x - 40;
        },
        50...89 => |x| {
            try roman.append(allocator, 'L');
            continue :loop x - 50;
        },
        90...99 => |x| {
            try roman.appendSlice(allocator, "XC");
            continue :loop x - 90;
        },
        100...399 => |x| {
            try roman.append(allocator, 'C');
            continue :loop x - 100;
        },
        400...499 => |x| {
            try roman.appendSlice(allocator, "CD");
            continue :loop x - 400;
        },
        500...899 => |x| {
            try roman.append(allocator, 'D');
            continue :loop x - 500;
        },
        900...999 => |x| {
            try roman.appendSlice(allocator, "CM");
            continue :loop x - 900;
        },
        else => |x| {
            try roman.append(allocator, 'M');
            continue :loop x - 1000;
        },
    }

    return try roman.toOwnedSlice(allocator);
}
