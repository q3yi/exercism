const std = @import("std");
const mem = std.mem;

pub const Category = enum {
    ones,
    twos,
    threes,
    fours,
    fives,
    sixes,
    full_house,
    four_of_a_kind,
    little_straight,
    big_straight,
    choice,
    yacht,
};

pub fn score(dice: [5]u3, category: Category) u32 {
    var counts: [6]u32 = .{ 0, 0, 0, 0, 0, 0 };

    for (dice) |d| {
        counts[d - 1] += 1;
    }

    return switch (category) {
        .ones => counts[0],
        .twos => counts[1] * 2,
        .threes => counts[2] * 3,
        .fours => counts[3] * 4,
        .fives => counts[4] * 5,
        .sixes => counts[5] * 6,
        .full_house => {
            if (mem.indexOfScalar(u32, &counts, 3)) |i| {
                if (mem.indexOfScalar(u32, &counts, 2)) |j| {
                    return @truncate((i + 1) * 3 + (j + 1) * 2);
                }
            }
            return 0;
        },
        .four_of_a_kind => for (counts, 1..) |c, x| {
            if (c >= 4) break @truncate(x * 4);
        } else 0,
        .little_straight => if (mem.eql(u32, counts[0..5], &[5]u32{ 1, 1, 1, 1, 1 })) 30 else 0,
        .big_straight => if (mem.eql(u32, counts[1..], &[5]u32{ 1, 1, 1, 1, 1 })) 30 else 0,
        .choice => {
            var sum: u32 = 0;
            for (dice) |x| sum += x;
            return sum;
        },
        .yacht => if (mem.indexOfScalar(u32, &counts, 5)) |_| 50 else 0,
    };
}
