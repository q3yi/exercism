const std = @import("std");

pub const SeriesError = error{
    InvalidCharacter,
    NegativeSpan,
    InsufficientDigits,
};

pub fn largestProduct(digits: []const u8, span: i32) SeriesError!u64 {
    if (digits.len < span) return SeriesError.InsufficientDigits;
    if (span < 0) return SeriesError.NegativeSpan;
    if (span == 0) return 1;

    var max: u64 = 0;
    var iter = std.mem.window(u8, digits, @intCast(span), 1);
    while (iter.next()) |window| {
        var product: u64 = 1;
        for (window) |n| {
            product *= switch (n) {
                '0'...'9' => n - '0',
                else => return SeriesError.InvalidCharacter,
            };
        }
        max = @max(max, product);
    }

    return max;
}
