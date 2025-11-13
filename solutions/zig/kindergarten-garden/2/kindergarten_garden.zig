const std = @import("std");

pub const Plant = enum {
    clover,
    grass,
    radishes,
    violets,

    pub fn fromChar(char: u8) Plant {
        return switch (char) {
            'G' => .grass,
            'C' => .clover,
            'R' => .radishes,
            'V' => .violets,
            else => unreachable,
        };
    }
};

pub fn plants(diagram: []const u8, student: []const u8) [4]Plant {
    const window: usize = (diagram.len - 1) / 2; // a '\n' char exists in the middle of diagram
    const offset: usize = student[0] - 'A';

    return [4]Plant{
        Plant.fromChar(diagram[offset * 2]),
        Plant.fromChar(diagram[offset * 2 + 1]),
        Plant.fromChar(diagram[offset * 2 + window + 1]),
        Plant.fromChar(diagram[offset * 2 + window + 2]),
    };
}
