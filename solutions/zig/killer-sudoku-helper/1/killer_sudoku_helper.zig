const std = @import("std");

pub fn combinations(buffer: []u9, sum: usize, size: usize, exclude: u9) []const u9 {
    const len = backtracking(&buffer, 0, 1, sum, size, exclude);
    return buffer[0..len];
}

fn backtracking(buf: *const []u9, ans: u9, num: u4, sum: usize, size: usize, exclude: u9) usize {
    if (num > 9 or num > sum or size == 0) return 0;

    if (num == sum and size == 1) {
        const x = ans | @as(u9, 1) << (num - 1);
        if (x & exclude != 0) return 0;
        buf.*[0] = x;
        return 1;
    }

    const c1 = backtracking(buf, ans, num + 1, sum, size, exclude);
    const c2 = backtracking(&(buf.*[c1..]), ans | @as(u9, 1) << (num - 1), num + 1, sum - num, size - 1, exclude);

    return c1 + c2;
}
