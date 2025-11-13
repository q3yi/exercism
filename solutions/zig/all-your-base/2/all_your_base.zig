const std = @import("std");
const mem = std.mem;
const math = std.math;

pub const ConversionError = error{
    InvalidInputBase,
    InvalidOutputBase,
    InvalidDigit,
};

/// Converts `digits` from `input_base` to `output_base`, returning a slice of digits.
/// Caller owns the returned memory.
pub fn convert(
    allocator: mem.Allocator,
    digits: []const u32,
    input_base: u32,
    output_base: u32,
) (mem.Allocator.Error || ConversionError)![]u32 {
    const decimal = try xBaseToDecimal(digits, input_base);
    return decimalToXBase(allocator, decimal, output_base);
}

fn xBaseToDecimal(digits: []const u32, base: u32) ConversionError!u32 {
    if (base < 2) return ConversionError.InvalidInputBase;

    var decimal: u32 = 0;
    for (digits, 1..) |digit, i| {
        if (digit >= base) return ConversionError.InvalidDigit;
        decimal += digit * math.pow(u32, base, @as(u32, @intCast(digits.len - i)));
    }

    return decimal;
}

fn decimalToXBase(
    allocator: mem.Allocator,
    decimal: u32,
    base: u32,
) (mem.Allocator.Error || ConversionError)![]u32 {
    if (base < 2) return ConversionError.InvalidOutputBase;

    var digits = try std.ArrayList(u32).initCapacity(allocator, 32);
    defer digits.deinit(allocator);

    var num = decimal;
    while (num != 0) : (num /= base) {
        try digits.append(allocator, @rem(num, base));
    }

    if (digits.items.len == 0) try digits.append(allocator, 0);

    mem.reverse(u32, digits.items);

    return digits.toOwnedSlice(allocator);
}

const testing = std.testing;

test "binary to decimal" {
    const expected = 5;
    const input = [_]u32{ 1, 0, 1 };
    const actual = try xBaseToDecimal(&input, 2);
    try testing.expectEqual(expected, actual);
}

test "decimal to hexadecimal" {
    const expected = [_]u32{ 1, 0 };
    const input: u32 = 16;
    const actual = try decimalToXBase(testing.allocator, input, 16);
    defer testing.allocator.free(actual);
    try testing.expectEqualSlices(u32, &expected, actual);
}
