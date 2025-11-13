pub fn isIsogram(str: []const u8) bool {
    var bitmap: u26 = 0;
    for (str) |char| {
        const offset = switch (char) {
            'A'...'Z' => char - 'A',
            'a'...'z' => char - 'a',
            else => continue,
        };

        const bit = @as(u26, 1) << @intCast(offset);

        if (bitmap & bit != 0) return false;
        bitmap |= bit;
    }
    return true;
}
