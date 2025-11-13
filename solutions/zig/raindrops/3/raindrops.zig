const std = @import("std");

pub fn convert(buffer: []u8, n: u32) []const u8 {
    var stream = std.Io.Writer.fixed(buffer);
    if (n % 3 == 0) _ = stream.write("Pling") catch unreachable;
    if (n % 5 == 0) _ = stream.write("Plang") catch unreachable;
    if (n % 7 == 0) _ = stream.write("Plong") catch unreachable;

    if (stream.end == 0) {
        stream.printInt(n, 10, .lower, .{}) catch unreachable;
    }

    return stream.buffered();
}
