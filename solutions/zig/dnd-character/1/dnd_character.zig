const std = @import("std");

pub fn modifier(score: i8) i8 {
    return @intFromFloat(@floor((@as(f32, @floatFromInt(score)) - 10) / 2));
}

pub fn ability() i8 {
    var dices = [_]i8{0} ** 4;
    const rand = std.crypto.random;

    for (&dices) |*n| {
        n.* = rand.intRangeAtMost(i8, 1, 6);
    }

    std.mem.sort(i8, &dices, {}, std.sort.desc(i8));

    return dices[0] + dices[1] + dices[2];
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
        const hitpoints = modifier(constitution) + 10;
        return .{
            .strength = ability(),
            .dexterity = ability(),
            .constitution = constitution,
            .intelligence = ability(),
            .wisdom = ability(),
            .charisma = ability(),
            .hitpoints = hitpoints,
        };
    }
};
