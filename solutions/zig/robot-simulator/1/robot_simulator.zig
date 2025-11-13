const std = @import("std");

pub const Direction = enum(u2) {
    north,
    east,
    south,
    west,

    pub fn turnRight(self: Direction) Direction {
        const x, _ = @addWithOverflow(@intFromEnum(self), 1);
        return @enumFromInt(x);
    }

    pub fn turnLeft(self: Direction) Direction {
        const x, _ = @subWithOverflow(@intFromEnum(self), 1);
        return @enumFromInt(x);
    }
};

pub const Robot = struct {
    x: i32,
    y: i32,
    direction: Direction,

    pub fn init(x: i32, y: i32, direction: Direction) Robot {
        return .{ .x = x, .y = y, .direction = direction };
    }

    pub fn move(self: *Robot, instructions: []const u8) void {
        for (instructions) |order| {
            switch (order) {
                'L' => self.direction = self.direction.turnLeft(),
                'R' => self.direction = self.direction.turnRight(),
                'A' => switch (self.direction) {
                    .north => self.y += 1,
                    .east => self.x += 1,
                    .south => self.y -= 1,
                    .west => self.x -= 1,
                },
                else => unreachable,
            }
        }
    }
};

test "turn right" {
    try std.testing.expectEqual(Direction.north.turnRight(), .east);
    try std.testing.expectEqual(Direction.east.turnRight(), .south);
    try std.testing.expectEqual(Direction.south.turnRight(), .west);
    try std.testing.expectEqual(Direction.west.turnRight(), .north);
}

test "turn left" {
    try std.testing.expectEqual(Direction.north.turnLeft(), .west);
    try std.testing.expectEqual(Direction.east.turnLeft(), .north);
    try std.testing.expectEqual(Direction.south.turnLeft(), .east);
    try std.testing.expectEqual(Direction.west.turnLeft(), .south);
}
