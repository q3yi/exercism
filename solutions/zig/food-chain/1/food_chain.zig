const std = @import("std");

pub fn recite(buffer: []u8, start_verse: u32, end_verse: u32) ![]const u8 {
    std.debug.assert(start_verse > 0 and start_verse <= end_verse and end_verse <= 8);

    var writer = std.Io.Writer.fixed(buffer);
    for (start_verse..end_verse + 1) |i| {
        if (writer.end != 0) {
            try writer.writeAll("\n\n");
        }

        const animal = animals[i];
        try writer.print("I know an old lady who swallowed a {s}.\n", .{animal});
        if (std.mem.eql(u8, animal, "horse")) {
            try writer.writeAll("She's dead, of course!");
            break;
        } else {
            try writer.writeAll(descriptions[i]);
        }

        var j = i;
        while (j > 1) : (j -= 1) {
            if (j - 1 == 2) {
                try writer.writeAll("She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.\n");
            } else {
                try writer.print("She swallowed the {s} to catch the {s}.\n", .{ animals[j], animals[j - 1] });
            }
        }

        try writer.writeAll("I don't know why she swallowed the fly. Perhaps she'll die.");
    }

    return writer.buffered();
}

const animals = [_][]const u8{ "", "fly", "spider", "bird", "cat", "dog", "goat", "cow", "horse" };
const descriptions = [_][]const u8{
    "",
    "",
    "It wriggled and jiggled and tickled inside her.\n",
    "How absurd to swallow a bird!\n",
    "Imagine that, to swallow a cat!\n",
    "What a hog, to swallow a dog!\n",
    "Just opened her throat and swallowed a goat!\n",
    "I don't know how she swallowed a cow!\n",
};
