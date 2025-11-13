const std = @import("std");

pub fn encode(buffer: []u8, string: []const u8) []u8 {
    var writer = std.Io.Writer.fixed(buffer);

    var prev: u8 = if (string.len > 0) string[0] else return "";
    var count: usize = 0;
    for (string) |ch| {
        if (ch != prev) {
            if (count != 1) writer.print("{}", .{count}) catch unreachable;
            writer.writeByte(prev) catch unreachable;

            prev = ch;
            count = 1;
        } else count += 1;
    }

    if (count != 1) writer.print("{}", .{count}) catch unreachable;
    writer.writeByte(prev) catch unreachable;

    return writer.buffered();
}

pub fn decode(buffer: []u8, string: []const u8) []u8 {
    var writer = std.Io.Writer.fixed(buffer);

    var count: usize = 0;
    for (string) |ch| {
        switch (ch) {
            '0'...'9' => count = count * 10 + (ch - '0'),
            else => {
                if (count == 0) {
                    writer.writeByte(ch) catch unreachable;
                    continue;
                }

                for (0..count) |_| writer.writeByte(ch) catch unreachable;
                count = 0;
            },
        }
    }

    return writer.buffered();
}
