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

const Students = struct {
    const names = [12][]const u8{
        "Alice", "Bob",     "Charlie", "David",  "Eve",     "Fred",
        "Ginny", "Harriet", "Ileana",  "Joseph", "Kincaid", "Larry",
    };

    fn findByName(name: []const u8) usize {
        for (names, 0..) |stu_name, i| {
            if (std.mem.eql(u8, name, stu_name)) return i;
        } else unreachable;
    }
};

pub fn plants(diagram: []const u8, student: []const u8) [4]Plant {
    const window_len: usize = (diagram.len - 1) / 2;
    const offset = Students.findByName(student);

    return [4]Plant{
        Plant.fromChar(diagram[offset * 2]),
        Plant.fromChar(diagram[offset * 2 + 1]),
        Plant.fromChar(diagram[offset * 2 + window_len + 1]),
        Plant.fromChar(diagram[offset * 2 + window_len + 2]),
    };
}
