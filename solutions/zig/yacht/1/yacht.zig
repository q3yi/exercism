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
    var counts: [6]u3 = undefined;
    @memset(&counts, 0);

    for (dice) |d| {
        counts[d - 1] += 1;
    }

    return switch (category) {
        .ones => counts[0],
        .twos => counts[1] * 2,
        .threes => @as(u32, counts[2]) * 3,
        .fours => @as(u32, counts[3]) * 4,
        .fives => @as(u32, counts[4]) * 5,
        .sixes => @as(u32, counts[5]) * 6,
        .full_house => {
            if (mem.indexOfScalar(u3, &counts, 3)) |i| {
                if (mem.indexOfScalar(u3, &counts, 2)) |j| {
                    return @truncate((i + 1) * 3 + (j + 1) * 2);
                }
            }
            return 0;
        },
        .four_of_a_kind => {
            return for (counts, 1..) |c, x| {
                if (c >= 4) break @truncate(x * 4);
            } else 0;
        },
        .little_straight => {
            const flag = for (counts[0..5]) |x| {
                if (x != 1) break false;
            } else true;
            return if (flag) 30 else 0;
        },
        .big_straight => {
            const flag = for (counts[1..]) |x| {
                if (x != 1) break false;
            } else true;
            return if (flag) 30 else 0;
        },
        .choice => {
            var sum: u32 = 0;
            for (dice) |x| sum += x;
            return sum;
        },
        .yacht => if (mem.indexOfScalar(u3, &counts, 5)) |_| 50 else 0,
    };
}
