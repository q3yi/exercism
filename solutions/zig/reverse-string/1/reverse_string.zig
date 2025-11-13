/// Writes a reversed copy of `s` to `buffer`.
pub fn reverse(buffer: []u8, s: []const u8) []u8 {
    const len = s.len;
    for (s, 1..) |ch, i| {
        buffer[len - i] = ch;
    }

    return buffer[0..len];
}
