pub fn isIsogram(str: []const u8) bool {
    var bitmap: [26]bool = [_]bool{false} ** 26;
    for (str) |char| {
        const idx = switch (char) {
            'A'...'Z' => char - 'A',
            'a'...'z' => char - 'a',
            else => continue,
        };

        if (bitmap[idx]) return false;

        bitmap[idx] = true;
    }
    return true;
}
