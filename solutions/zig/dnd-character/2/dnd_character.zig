const std = @import("std");
const rand = std.crypto.random;

pub fn modifier(score: i8) i8 {
    return @divFloor(score - 10, 2);
}

pub fn ability() i8 {
    var sum: i8 = 0;
    var lowest: i8 = 6;

    for (0..4) |_| {
        const r = rand.intRangeAtMost(i8, 1, 6);
        sum += r;
        lowest = @min(lowest, r);
    }

    return sum - lowest;
}

pub const Character = struct {
    strength: i8,
    dexterity: i8,
    constitution: i8,
    intelligence: i8,
    wisdom: i8,
    charisma: i8,
    hitpoints: i8,

    pub fn init() Character {
        const constitution = ability();
        return .{
            .strength = ability(),
            .dexterity = ability(),
            .constitution = constitution,
            .intelligence = ability(),
            .wisdom = ability(),
            .charisma = ability(),
            .hitpoints = modifier(constitution) + 10,
        };
    }
};
