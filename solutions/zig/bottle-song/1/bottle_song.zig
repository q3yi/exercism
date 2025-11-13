const std = @import("std");

pub fn recite(buffer: []u8, start_bottles: u32, take_down: u32) []const u8 {
    var end: usize = 0;
    for (0..take_down) |n| {
        if (n != 0) {
            buffer[end] = '\n';
            buffer[end + 1] = '\n';
            end += 2;
        }

        const s = singleRecite(buffer[end..], @intCast(start_bottles - n));
        end += s.len;
    }

    return buffer[0..end];
}

const format_str =
    \\{s} green {s} hanging on the wall,
    \\{s} green {s} hanging on the wall,
    \\And if one green bottle should accidentally fall,
    \\There'll be {s} green {s} hanging on the wall.
;

const nums = [_][]const u8{ "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten" };
const nums_lower = [_][]const u8{ "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten" };

fn singleRecite(buffer: []u8, bottles: u32) []const u8 {
    const num, const unit, const rem, const unit1 = switch (bottles) {
        1 => .{ "One", "bottle", "no", "bottles" },
        2...10 => .{ nums[bottles - 1], "bottles", nums_lower[bottles - 2], if (bottles - 2 == 0) "bottle" else "bottles" },
        else => unreachable,
    };

    return std.fmt.bufPrint(buffer, format_str, .{ num, unit, num, unit, rem, unit1 }) catch unreachable;
}
