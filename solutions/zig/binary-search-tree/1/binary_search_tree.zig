const std = @import("std");
const mem = std.mem;

pub const Node = struct {
    data: i32,
    left: ?*Node,
    right: ?*Node,

    fn init(allocator: mem.Allocator, data: i32) mem.Allocator.Error!*Node {
        const n = try allocator.create(Node);
        n.* = .{ .data = data, .left = null, .right = null };
        return n;
    }

    fn deinit(self: *Node, allocator: mem.Allocator) void {
        if (self.left) |left| left.deinit(allocator);
        if (self.right) |right| right.deinit(allocator);
        allocator.destroy(self);
    }

    fn insert(self: *Node, node: *Node) void {
        if (self.data >= node.data) {
            if (self.left) |left| left.insert(node) else self.left = node;
        } else {
            if (self.right) |right| right.insert(node) else self.right = node;
        }
    }
};

pub const Tree = struct {
    allocator: mem.Allocator,
    root: ?*Node,

    pub fn init(allocator: mem.Allocator) Tree {
        return .{ .allocator = allocator, .root = null };
    }

    pub fn deinit(self: *Tree) void {
        if (self.root) |root| root.deinit(self.allocator);
    }

    pub fn insert(self: *Tree, data: i32) mem.Allocator.Error!void {
        const node = try Node.init(self.allocator, data);
        if (self.root) |root| {
            root.insert(node);
        } else {
            self.root = node;
        }
    }

    pub fn sortedData(self: *const Tree, allocator: mem.Allocator) mem.Allocator.Error![]i32 {
        if (self.root == null) return &.{};

        var sorted: std.ArrayList(i32) = .empty;
        errdefer sorted.deinit(allocator);

        try dfs(allocator, &sorted, self.root.?);

        return try sorted.toOwnedSlice(allocator);
    }

    fn dfs(allocator: mem.Allocator, values: *std.ArrayList(i32), node: *Node) mem.Allocator.Error!void {
        if (node.left) |left| try dfs(allocator, values, left);
        try values.append(allocator, node.data);
        if (node.right) |right| try dfs(allocator, values, right);
    }
};
