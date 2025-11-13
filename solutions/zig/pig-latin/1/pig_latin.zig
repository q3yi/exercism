const std = @import("std");
const mem = std.mem;

pub fn translate(allocator: mem.Allocator, phrase: []const u8) mem.Allocator.Error![]u8 {
    std.debug.assert(phrase.len != 0);

    var words = std.ArrayList([]u8).empty;
    defer words.deinit(allocator);
    defer for (words.items) |x| allocator.free(x);

    var iter = std.mem.tokenizeScalar(u8, phrase, ' ');
    while (iter.next()) |word| {
        const w = try translateSingleWord(allocator, word);
        try words.append(allocator, w);
    }

    return std.mem.join(allocator, " ", words.items);
}

fn translateSingleWord(allocator: mem.Allocator, word: []const u8) mem.Allocator.Error![]u8 {
    std.debug.assert(word.len != 0);

    const buf = try allocator.alloc(u8, word.len * 2 + 2);
    defer allocator.free(buf);

    @memcpy(buf[0..word.len], word);
    const start = for (word, 0..) |ch, i| {
        switch (ch) {
            'a', 'o', 'i', 'e', 'u' => {
                break i;
            },
            'x' => {
                if (i == 0 and word.len > 1 and word[1] == 'r') {
                    break 0;
                } else buf[word.len + i] = ch;
            },
            'y' => {
                if (i == 0 and word.len > 1 and word[1] == 't') {
                    break 0;
                } else if (i == 0) {
                    buf[word.len + i] = ch;
                } else break i;
            },
            'q' => {
                if (i + 1 < word.len and word[i + 1] == 'u') {
                    buf[word.len + i] = 'q';
                    buf[word.len + i + 1] = 'u';
                    break i + 2;
                } else {
                    buf[word.len + i] = ch;
                }
            },
            else => buf[word.len + i] = ch,
        }
    } else word.len;

    buf[start + word.len] = 'a';
    buf[start + word.len + 1] = 'y';

    return try allocator.dupe(u8, buf[start .. start + word.len + 2]);
}
