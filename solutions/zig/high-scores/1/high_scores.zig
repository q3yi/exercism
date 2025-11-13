const std = @import("std");

pub const HighScores = struct {
    // This struct, as well as its fields and methods, needs to be implemented.
    top1: ?i32 = null,
    top2: ?i32 = null,
    top3: ?i32 = null,
    last: ?i32 = null,

    pub fn init(scores: []const i32) HighScores {
        if (scores.len == 0) return .{};

        var hs = HighScores{ .last = scores[scores.len - 1] };

        var top1_idx: usize = 0;
        for (scores, 0..) |s, i| {
            if (hs.top1) |t1| {
                if (s > t1) {
                    hs.top1 = s;
                    top1_idx = i;
                }
            } else {
                hs.top1 = s;
                top1_idx = i;
            }
        }

        var top2_idx: usize = 0;
        for (scores, 0..) |s, i| {
            if (i == top1_idx) continue;

            if (hs.top2) |t2| {
                if (s > t2) {
                    hs.top2 = s;
                    top2_idx = i;
                }
            } else {
                hs.top2 = s;
                top2_idx = i;
            }
        }

        var top3_idx: usize = 0;
        for (scores, 0..) |s, i| {
            if (i == top1_idx or i == top2_idx) continue;

            if (hs.top3) |t3| {
                if (s > t3) {
                    hs.top3 = s;
                    top3_idx = i;
                }
            } else {
                hs.top3 = s;
                top3_idx = i;
            }
        }

        return hs;
    }

    pub fn latest(self: *const HighScores) ?i32 {
        return self.last;
    }

    pub fn personalBest(self: *const HighScores) ?i32 {
        return self.top1;
    }

    pub fn personalTopThree(self: *const HighScores) []const i32 {
        if (self.top3) |t3| {
            return &[3]i32{ self.top1.?, self.top2.?, t3 };
        }

        if (self.top2) |_| {
            return &[2]i32{ self.top1.?, self.top2.? };
        }

        if (self.top1) |t1| {
            return &[1]i32{t1};
        }

        return &[_]i32{};
    }
};
