const std = @import("std");
const mem = std.mem;

pub const TraversalError = error{
    DifferentLengths,
    DifferentItems,
    NonUniqueItems,
};

pub const Node = struct {
    data: u8,
    left: ?*Node = null,
    right: ?*Node = null,

    const Self = @This();

    pub fn init(allocator: mem.Allocator, data: u8) mem.Allocator.Error!*Self {
        const node = try allocator.create(Self);
        node.data = data;
        return node;
    }

    pub fn deinit(self: *Self, allocator: mem.Allocator) void {
        if (self.left) |left| left.deinit(allocator);
        if (self.right) |right| right.deinit(allocator);
        allocator.destroy(self);
    }
};

pub const Tree = struct {
    allocator: mem.Allocator,
    root: ?*Node,

    pub fn initFromTraversals(allocator: mem.Allocator, preorder: []const u8, inorder: []const u8) (mem.Allocator.Error || TraversalError)!Tree {
        const root = try buildNode(allocator, preorder, inorder);
        return .{ .allocator = allocator, .root = root };
    }

    fn buildNode(allocator: mem.Allocator, preorder: []const u8, inorder: []const u8) (mem.Allocator.Error || TraversalError)!?*Node {
        if (preorder.len == 0 and inorder.len == 0) return null;
        if (preorder.len != inorder.len) return TraversalError.DifferentLengths;

        const root_data = preorder[0];
        if (std.mem.indexOfScalar(u8, inorder, root_data)) |index| {
            if (std.mem.indexOfScalarPos(u8, inorder, index + 1, root_data)) |_| return TraversalError.NonUniqueItems;

            const node = try Node.init(allocator, root_data);
            errdefer node.deinit(allocator);

            node.left = try buildNode(allocator, preorder[1 .. index + 1], inorder[0..index]);
            node.right = try buildNode(allocator, preorder[index + 1 ..], inorder[index + 1 ..]);

            return node;
        } else return TraversalError.DifferentItems;
    }

    pub fn deinit(self: *Tree) void {
        if (self.root) |root| root.deinit(self.allocator);
    }
};
