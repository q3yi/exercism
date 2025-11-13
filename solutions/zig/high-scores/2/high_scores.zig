const std = @import("std");

pub const HighScores = struct {
    // This struct, as well as its fields and methods, needs to be implemented.
    top3: [3]i32 = undefined,
    last: ?i32 = null,
    count: usize = 0,

    pub fn init(scores: []const i32) HighScores {
        if (scores.len == 0) return .{};

        var hs = HighScores{ .top3 = [_]i32{0} ** 3, .last = scores[scores.len - 1] };

        var buffer: [16]u8 = undefined;
        var fba = std.heap.FixedBufferAllocator.init(&buffer);
        const allocator = fba.allocator();

        var queue = std.PriorityQueue(i32, void, compare).init(allocator, {});

        queue.ensureTotalCapacityPrecise(4) catch unreachable;

        for (scores) |s| {
            queue.add(s) catch unreachable;
            if (queue.count() > 3) _ = queue.remove();
        }

        if (queue.count() > 3) _ = queue.remove();

        var count = queue.count();
        hs.count = count;

        while (count > 0) : (count -= 1) {
            hs.top3[count - 1] = queue.remove();
        }

        return hs;
    }

    pub fn latest(self: *const HighScores) ?i32 {
        return self.last;
    }

    pub fn personalBest(self: *const HighScores) ?i32 {
        return if (self.count > 0) self.top3[0] else null;
    }

    pub fn personalTopThree(self: *const HighScores) []const i32 {
        return self.top3[0..self.count];
    }
};

fn compare(_: void, a: i32, b: i32) std.math.Order {
    return std.math.order(a, b);
}
