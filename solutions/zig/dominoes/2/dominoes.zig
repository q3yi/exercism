const std = @import("std");
const mem = std.mem;

pub fn canChain(allocator: mem.Allocator, stones: []const [2]u3) mem.Allocator.Error!bool {
    if (stones.len == 0) return true;

    // var vertice_degrees: std.AutoHashMap(u3, u32) = .init(allocator);
    // defer vertice_degrees.deinit();
    //
    // for (stones) |edge| {
    //     const point_a = try vertice_degrees.getOrPutValue(edge[0], 0);
    //     point_a.value_ptr.* += 1;
    //     const point_b = try vertice_degrees.getOrPutValue(edge[1], 0);
    //     point_b.value_ptr.* += 1;
    // }
    //
    // var odd_degree_count: usize = 0;
    // var degree_iter = vertice_degrees.valueIterator();
    // while (degree_iter.next()) |degree| {
    //     if (degree.* % 2 == 1) odd_degree_count += 1;
    // }
    //
    // if (odd_degree_count != 0 or odd_degree_count != 2) return false;

    var union_find = UnionFind.init(allocator);
    defer union_find.deinit();

    for (stones) |edge| {
        try union_find.@"union"(edge[0], edge[1]);
    }

    var parent_iter = union_find.parents.valueIterator();
    const parent = parent_iter.next().?.*;
    while (parent_iter.next()) |ptr| {
        if (parent != ptr.*) return false;
    }

    return true;
}

const UnionFind = struct {
    allocator: mem.Allocator,
    parents: std.AutoHashMap(u3, u3),

    const Self = @This();

    fn init(allocator: mem.Allocator) Self {
        return .{ .allocator = allocator, .parents = .init(allocator) };
    }

    fn deinit(self: *Self) void {
        self.parents.deinit();
    }

    fn find(self: *Self, point: u3) mem.Allocator.Error!u3 {
        const entry = try self.parents.getOrPutValue(point, point);
        if (entry.value_ptr.* != point) entry.value_ptr.* = try self.find(entry.value_ptr.*);

        return entry.value_ptr.*;
    }

    fn @"union"(self: *Self, point_a: u3, point_b: u3) mem.Allocator.Error!void {
        const parent_a = try self.find(point_a);
        const parent_b = try self.find(point_b);

        if (parent_a != parent_b) {
            const parent = @min(parent_a, parent_b);
            try self.parents.put(point_a, parent);
            try self.parents.put(point_b, parent);
        }
    }
};
