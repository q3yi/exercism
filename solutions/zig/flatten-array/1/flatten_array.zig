const std = @import("std");
const mem = std.mem;

pub const Box = union(enum) {
    none,
    one: i12,
    many: []const Box,
};

pub fn flatten(allocator: mem.Allocator, box: Box) mem.Allocator.Error![]i12 {
    var flatten_list = try std.ArrayList(i12).initCapacity(allocator, 32);
    defer flatten_list.deinit(allocator);

    try flatten_rec(allocator, &flatten_list, box);

    return flatten_list.toOwnedSlice(allocator);
}

pub fn flatten_rec(allocator: mem.Allocator, list: *std.ArrayList(i12), box: Box) mem.Allocator.Error!void {
    switch (box) {
        .one => |num| try list.append(allocator, num),
        .many => |boxes| for (boxes) |b| try flatten_rec(allocator, list, b),
        else => {},
    }
}
