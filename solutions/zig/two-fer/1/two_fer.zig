const std = @import("std");

pub fn twoFer(buffer: []u8, name: ?[]const u8) ![]u8 {
    var writer = std.Io.Writer.fixed(buffer);
    if (name) |person| {
        try writer.print("One for {s}, one for me.", .{person});
    } else {
        try writer.writeAll("One for you, one for me.");
    }

    return writer.buffered();
}
