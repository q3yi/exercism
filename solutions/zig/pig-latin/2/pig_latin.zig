const std = @import("std");
const mem = std.mem;

pub fn translate(allocator: mem.Allocator, phrase: []const u8) mem.Allocator.Error![]u8 {
    std.debug.assert(phrase.len != 0);

    const words_num = std.mem.count(u8, phrase, " ") + 1;
    var buf = try allocator.alloc(u8, phrase.len + 2 * words_num);

    var buf_used: usize = 0;
    var iter = std.mem.tokenizeScalar(u8, phrase, ' ');
    while (iter.next()) |word| {
        const split_at = for (word, 0..) |ch, i| {
            switch (ch) {
                'a', 'o', 'i', 'e', 'u' => break i, // rule 1, rule 2
                'x' => if (i == 0 and word.len > 1 and word[1] == 'r') break 0, // rule 1: 'xr'
                'y' => {
                    if (i == 0 and word.len > 1 and word[1] == 't') break 0; // rule 1: 'yt'
                    if (i == 0) continue; // y not belong to rule 1 and rule  4
                    break i; // rule 4
                },
                'q' => if (i + 1 < word.len and word[i + 1] == 'u') break i + 2, // rule 3
                else => {},
            }
        } else 0;

        std.mem.copyForwards(u8, buf[buf_used..], word[split_at..]);
        std.mem.copyForwards(u8, buf[buf_used + word.len - split_at ..], word[0 .. split_at + 1]);
        std.mem.copyForwards(u8, buf[buf_used + word.len ..], "ay");
        buf_used += word.len + 2;

        if (buf_used != buf.len) {
            buf[buf_used] = ' ';
            buf_used += 1;
        }
    }

    return buf;
}
