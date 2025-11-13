const std = @import("std");
const mem = std.mem;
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

fn bfs(bucket_one: u64, bucket_two: u64, goal: u64, start_bucket: BucketId) mem.Allocator.Error!?Result {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    const allocator = gpa.allocator();

    var viewed = try allocator.alloc([]bool, bucket_one + 1);
    for (0..viewed.len) |i| {
        viewed[i] = allocator.alloc(bool, bucket_two + 1) catch |e| {
            for (0..i) |j| allocator.free(viewed[j]);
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
    var start_from = try Path.init(allocator, 0, 0, 1);
    if (start_bucket == .one) start_from.*.one = bucket_one else start_from.*.two = bucket_two;

    queue.append(&start_from.node);
    defer while (queue.pop()) |n| {
        const p: *Path = @fieldParentPtr("node", n);
        p.deinit(allocator);
    };

    while (queue.popFirst()) |node| {
        const path: *Path = @fieldParentPtr("node", node);
        defer path.deinit(allocator);

        // std.debug.print("one: {}, two: {}, moves: {}, goal: {}\n", .{ path.one, path.two, path.moves, goal });
        if (path.one == goal) return .{ .moves = path.moves, .goal_bucket = .one, .other_bucket = path.two };
        if (path.two == goal) return .{ .moves = path.moves, .goal_bucket = .two, .other_bucket = path.one };

        viewed[path.one][path.two] = true;

        // I don't understand, WHY???
        const flag = switch (start_bucket) {
            .one => path.one == 0 and path.two == bucket_two,
            .two => path.two == 0 and path.one == bucket_one,
        };
        if (flag) continue;

        if (!viewed[0][path.two]) { // empty bucket one
            const p = try Path.init(allocator, 0, path.two, path.moves + 1);
            queue.append(&p.node);
        }

        if (!viewed[bucket_one][path.two]) { // fill bucket one
            const p = try Path.init(allocator, bucket_one, path.two, path.moves + 1);
            queue.append(&p.node);
        }

        if (!viewed[path.one][0]) { // empty bucket two
            const p = try Path.init(allocator, path.one, 0, path.moves + 1);
            queue.append(&p.node);
        }

        if (!viewed[path.one][bucket_two]) { // fill bucket two
            const p = try Path.init(allocator, path.one, bucket_two, path.moves + 1);
            queue.append(&p.node);
        }

        const total = path.one + path.two;
        var one = if (total > bucket_two) total - bucket_two else 0;
        var two = @min(total, bucket_two);
        if (!viewed[one][two]) { // pour bucket one into bucket two
            const p = try Path.init(allocator, one, two, path.moves + 1);
            queue.append(&p.node);
        }

        one = @min(total, bucket_one);
        two = if (total > bucket_one) total - bucket_one else 0;
        if (!viewed[one][two]) { // pour bucket two into bucket one
            const p = try Path.init(allocator, one, two, path.moves + 1);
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

    fn init(allocator: mem.Allocator, one: u64, two: u64, moves: u64) mem.Allocator.Error!*Path {
        const p = try allocator.create(Path);
        p.* = .{ .one = one, .two = two, .moves = moves, .node = .{} };
        return p;
    }

    fn deinit(self: *Path, allocator: mem.Allocator) void {
        allocator.destroy(self);
    }
};
