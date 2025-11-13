const std = @import("std");
const math = std.math;

pub fn isArmstrongNumber(num: u128) bool {
    const digits: u128 = if (num == 0) 1 else math.log10(num) + 1;

    var sum: u128 = 0;
    var tmp = num;
    while (tmp > 0 and sum < num) : (tmp /= 10) {
        sum += math.pow(u128, tmp % 10, digits);
    }

    return sum == num;
}
