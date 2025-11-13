const std = @import("std");
const math = std.math;

fn calcArmstrongNumber(n: usize, num: u128, result: *u128) usize {
    if (num < 10) {
        result.* += math.pow(u128, num, @as(u128, n));
        return n;
    }

    const power = calcArmstrongNumber(n + 1, num / 10, result);
    result.* += math.pow(u128, @rem(num, 10), power);

    return power;
}

pub fn isArmstrongNumber(num: u128) bool {
    var calc: u128 = 0;
    _ = calcArmstrongNumber(1, num, &calc);
    return calc == num;
}
