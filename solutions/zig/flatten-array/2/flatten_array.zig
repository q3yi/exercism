const std = @import("std");
const mem = std.mem;

pub const Box = union(enum) {
    none,
    one: i12,
    many: []const Box,
};

pub fn flatten(allocator: mem.Allocator, box: Box) mem.Allocator.Error![]i12 {
    var list = try std.ArrayList(i12).initCapacity(allocator, 32);
    defer list.deinit(allocator);

    var stack = try std.ArrayList(Box).initCapacity(allocator, 32);
    defer stack.deinit(allocator);

    try stack.append(allocator, box);
    while (stack.pop()) |n| {
        switch (n) {
            .one => |x| try list.append(allocator, x),
            .many => |boxes| {
                var iter = mem.reverseIterator(boxes);
                while (iter.next()) |x| {
                    try stack.append(allocator, x);
                }
            },
            .none => continue,
        }
    }

    return list.toOwnedSlice(allocator);
}
