const std = @import("std");

pub fn total(basket: []const u32) u32 {
    var counts: [5]u32 = [_]u32{0} ** 5;
    for (basket) |x| counts[x - 1] += 1;

    std.mem.sort(u32, &counts, {}, comptime std.sort.asc(u32));

    const one_book = counts[4] - counts[3];
    const two_books = counts[3] - counts[2];
    var three_books = counts[2] - counts[1];
    var four_books = counts[1] - counts[0];
    var five_books = counts[0];

    const better_four = @min(five_books, three_books);
    five_books -= better_four;
    three_books -= better_four;
    four_books += 2 * better_four;

    return one_book * 800 + 2 * two_books * 760 + 3 * three_books * 720 + 4 * four_books * 640 + 5 * five_books * 600;
}
