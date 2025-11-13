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
    if (input_base < 2) return ConversionError.InvalidInputBase;
    if (output_base < 2) return ConversionError.InvalidOutputBase;

    var decimal: u32 = 0;
    for (digits, 1..) |digit, i| {
        if (digit >= input_base) return ConversionError.InvalidDigit;
        decimal += digit * math.pow(u32, input_base, @as(u32, @intCast(digits.len - i)));
    }

    var output = try std.ArrayList(u32).initCapacity(allocator, 2 * digits.len);
    errdefer output.deinit(allocator);

    while (decimal != 0) : (decimal /= output_base) {
        try output.append(allocator, @rem(decimal, output_base));
    }

    if (output.items.len == 0) try output.append(allocator, 0);

    mem.reverse(u32, output.items);

    return output.toOwnedSlice(allocator);
}
