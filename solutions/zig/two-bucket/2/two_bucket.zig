const std = @import("std");
const DoublyLinkedList = std.DoublyLinkedList;

pub const BucketId = enum {
    one,
    two,
};

pub const Result = struct {
    moves: u64,
    goal_bucket: BucketId,
    other_bucket: u64,
};

pub fn measure(bucket_one: u64, bucket_two: u64, goal: u64, start_bucket: BucketId) ?Result {
    if (goal > @max(bucket_one, bucket_two)) return null;
    if (goal % std.math.gcd(bucket_one, bucket_two) != 0) return null;

    return bfs(bucket_one, bucket_two, goal, start_bucket) catch null;
}

fn bfs(bucket_one: u64, bucket_two: u64, goal: u64, start_bucket: BucketId) std.mem.Allocator.Error!?Result {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();

    var viewed = try allocator.alloc([]bool, bucket_one + 1);
    for (0..viewed.len) |i| {
        viewed[i] = allocator.alloc(bool, bucket_two + 1) catch |e| {
            for (0..i) |x| allocator.free(viewed[x]);
            allocator.free(viewed);
            return e;
        };
        @memset(viewed[i], false);
    }
    defer {
        for (viewed) |x| allocator.free(x);
        allocator.free(viewed);
    }

    // std.debug.print("cap one: {}, cap two: {}\n", .{ bucket_one, bucket_two });

    var queue: DoublyLinkedList = .{};
    var start = try allocator.create(Path);
    if (start_bucket == .one) {
        start.* = .{ .one = bucket_one, .two = 0, .moves = 1, .node = .{} };
    } else {
        start.* = .{ .one = 0, .two = bucket_two, .moves = 1, .node = .{} };
    }
    queue.append(&start.node);
    defer while (queue.pop()) |n| {
        const p: *Path = @fieldParentPtr("node", n);
        allocator.destroy(p);
    };

    while (queue.popFirst()) |node| {
        const path: *Path = @fieldParentPtr("node", node);
        defer allocator.destroy(path);

        // std.debug.print("one: {}, two: {}, moves: {}, goal: {}\n", .{ path.one, path.two, path.moves, goal });
        if (path.one == goal) return .{ .moves = path.moves, .goal_bucket = .one, .other_bucket = path.two };
        if (path.two == goal) return .{ .moves = path.moves, .goal_bucket = .two, .other_bucket = path.one };

        viewed[path.one][path.two] = true;

        // WHY, I don't understand???
        const flag = switch (start_bucket) {
            .one => path.one == 0 and path.two == bucket_two,
            .two => path.two == 0 and path.one == bucket_one,
        };

        if (flag) continue;

        if (!viewed[0][path.two]) { // empty bucket one
            const p = try allocator.create(Path);
            p.* = .{ .one = 0, .two = path.two, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }

        if (!viewed[bucket_one][path.two]) { // fill bucket one
            const p = try allocator.create(Path);
            p.* = .{ .one = bucket_one, .two = path.two, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }

        const one_1 = if (path.one + path.two > bucket_two) path.one + path.two - bucket_two else 0;
        const two_1 = @min(path.one + path.two, bucket_two);
        if (!viewed[one_1][two_1]) { // pour bucket one into bucket two
            const p = try allocator.create(Path);
            p.* = .{ .one = one_1, .two = two_1, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }

        if (!viewed[path.one][0]) { // empty bucket two
            const p = try allocator.create(Path);
            p.* = .{ .one = path.one, .two = 0, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }

        if (!viewed[path.one][bucket_two]) { // fill bucket two
            const p = try allocator.create(Path);
            p.* = .{ .one = path.one, .two = bucket_two, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }

        const one_2 = @min(path.one + path.two, bucket_one);
        const two_2 = if (path.one + path.two > bucket_one) path.one + path.two - bucket_one else 0;
        if (!viewed[one_2][two_2]) { // pour bucket two into bucket one
            const p = try allocator.create(Path);
            p.* = .{ .one = one_2, .two = two_2, .moves = path.moves + 1, .node = .{} };
            queue.append(&p.node);
        }
    }

    return null;
}

const Path = struct {
    one: u64,
    two: u64,
    moves: u64,
    node: DoublyLinkedList.Node,
};
