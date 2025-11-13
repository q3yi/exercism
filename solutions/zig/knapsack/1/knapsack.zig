const std = @import("std");
const mem = std.mem;

pub const Item = struct {
    weight: usize,
    value: usize,

    pub fn init(weight: usize, value: usize) Item {
        return .{ .weight = weight, .value = value };
    }
};

pub fn maximumValue(allocator: mem.Allocator, maximum_weight: usize, items: []const Item) !usize {
    _ = allocator;
    return backtracking(items, maximum_weight);
}

fn backtracking(items: []const Item, max: usize) usize {
    if (items.len == 0 or max == 0) return 0;

    const item = items[0];
    const with_item = if (item.weight <= max) item.value + backtracking(items[1..], max - item.weight) else 0;
    const without_item = backtracking(items[1..], max);

    return @max(with_item, without_item);
}
