const std = @import("std");

pub fn convert(buffer: []u8, n: u32) []const u8 {
    var stream = std.Io.Writer.fixed(buffer);
    var len: u32 = 0;
    if (n % 3 == 0) len += stream.write("Pling") catch unreachable;
    if (n % 5 == 0) len += stream.write("Plang") catch unreachable;
    if (n % 7 == 0) len += stream.write("Plong") catch unreachable;

    if (len == 0) {
        len = stream.printInt(n, 10, .lower, .{});
    }

    stream.flush() catch unreachable;

    return buffer[0..len];
}
