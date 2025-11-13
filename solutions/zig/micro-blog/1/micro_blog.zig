const std = @import("std");
const unicode = std.unicode;

pub fn truncate(phrase: []const u8) []const u8 {
    var utf8_str = unicode.Utf8View.init(phrase) catch unreachable;
    var iter = utf8_str.iterator();

    var buf: [64]u8 = undefined;
    var writer = std.Io.Writer.fixed(&buf);

    var count: u8 = 0;
    while (iter.nextCodepointSlice()) |codepoint| {
        writer.writeAll(codepoint) catch unreachable;

        count += 1;
        if (count == 5) break;
    }

    return writer.buffered();
}
