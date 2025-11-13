const std = @import("std");

pub fn recite(buffer: []u8, start_bottles: u32, take_down: u32) []const u8 {
    std.debug.assert(start_bottles > 0 and start_bottles <= 10);
    std.debug.assert(take_down > 0 and take_down <= start_bottles);

    var writer = std.Io.Writer.fixed(buffer);

    for (0..take_down) |n| {
        if (n != 0) {
            writer.writeAll("\n\n") catch unreachable;
        }

        const bottles: usize = @intCast(start_bottles - n);
        const num_str = nums_str[bottles];

        writer.print(format_str, .{
            std.ascii.toUpper(num_str[0]),
            num_str[1..],
            if (bottles == 1) "bottle" else "bottles",
            nums_str[bottles - 1],
            if (bottles - 1 == 1) "bottle" else "bottles",
        }) catch unreachable;
    }

    return writer.buffered();
}

const format_str =
    \\{0c}{1s} green {2s} hanging on the wall,
    \\{0c}{1s} green {2s} hanging on the wall,
    \\And if one green bottle should accidentally fall,
    \\There'll be {3s} green {4s} hanging on the wall.
;

const nums_str = [_][]const u8{ "no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten" };
