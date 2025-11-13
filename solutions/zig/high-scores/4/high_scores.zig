const std = @import("std");

const max_tops = 3;

pub const HighScores = struct {
    tops: [max_tops]i32 = undefined,
    last: ?i32 = null,
    count: usize = 0,

    pub fn init(scores: []const i32) HighScores {
        if (scores.len == 0) return .{};

        var buffer: [4 * (max_tops + 1)]u8 = undefined;
        var fba = std.heap.FixedBufferAllocator.init(&buffer);
        const allocator = fba.allocator();

        var queue = std.PriorityQueue(i32, void, compare).init(allocator, {});

        queue.ensureTotalCapacityPrecise(max_tops + 1) catch unreachable;

        for (scores) |s| {
            queue.add(s) catch unreachable;
            if (queue.count() > max_tops) _ = queue.remove();
        }

        if (queue.count() > max_tops) _ = queue.remove();

        var count = queue.count();

        var ret = HighScores{ .last = scores[scores.len - 1], .count = count };

        while (count > 0) : (count -= 1) {
            ret.tops[count - 1] = queue.remove();
        }

        return ret;
    }

    pub fn latest(self: *const HighScores) ?i32 {
        return self.last;
    }

    pub fn personalBest(self: *const HighScores) ?i32 {
        return if (self.count > 0) self.tops[0] else null;
    }

    pub fn personalTopThree(self: *const HighScores) []const i32 {
        return self.tops[0..self.count];
    }
};

fn compare(_: void, a: i32, b: i32) std.math.Order {
    return std.math.order(a, b);
}
