const std = @import("std");

const given = [_][]const u8{
    "a Partridge",
    "two Turtle Doves",
    "three French Hens",
    "four Calling Birds",
    "five Gold Rings",
    "six Geese-a-Laying",
    "seven Swans-a-Swimming",
    "eight Maids-a-Milking",
    "nine Ladies Dancing",
    "ten Lords-a-Leaping",
    "eleven Pipers Piping",
    "twelve Drummers Drumming",
};

const seqenues = [_][]const u8{
    "first",   "second", "third", "fourth", "fifth",    "sixth",
    "seventh", "eighth", "ninth", "tenth",  "eleventh", "twelfth",
};

pub fn recite(buffer: []u8, start_verse: u32, end_verse: u32) []const u8 {
    std.debug.assert(start_verse >= 1 and start_verse <= end_verse and end_verse <= 12);

    var writer = std.Io.Writer.fixed(buffer);

    for (start_verse - 1..end_verse) |num| {
        writer.print("On the {s} day of Christmas my true love gave to me: ", .{seqenues[num]}) catch unreachable;

        for (0..num) |i| {
            writer.writeAll(given[num - i]) catch unreachable;
            writer.writeAll(", ") catch unreachable;
        }

        if (num != 0) writer.writeAll("and ") catch unreachable;

        writer.writeAll(given[0]) catch unreachable;
        writer.writeAll(" in a Pear Tree.") catch unreachable;

        if (num != end_verse - 1) writer.writeByte('\n') catch unreachable;
    }

    return writer.buffered();
}
