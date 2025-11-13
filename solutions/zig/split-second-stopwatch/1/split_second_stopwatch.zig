const std = @import("std");
const mem = std.mem;

pub const StopwatchError = error{
    AlreadyRunning,
    NotRunning,
    NotStopped,
};

pub const StopwatchState = enum {
    ready,
    running,
    stopped,
};

pub const Stopwatch = struct {
    allocator: mem.Allocator,
    state: StopwatchState,
    secs: usize,
    laps: std.ArrayList(usize),

    pub fn init(allocator: mem.Allocator) Stopwatch {
        return .{ .allocator = allocator, .state = .ready, .secs = 0, .laps = .empty };
    }

    pub fn deinit(self: *Stopwatch) void {
        self.laps.deinit(self.allocator);
    }

    pub fn currentLap(self: *Stopwatch) [8]u8 {
        const previousLap = self.laps.getLastOrNull() orelse 0;
        return formatPeriod(self.secs - previousLap);
    }

    pub fn previousLaps(self: *Stopwatch) mem.Allocator.Error![][8]u8 {
        if (self.laps.items.len == 0) return &.{};

        var laps = try self.allocator.alloc([8]u8, self.laps.items.len);
        laps[0] = formatPeriod(self.laps.items[0]);

        for (1..laps.len) |i| {
            laps[i] = formatPeriod(self.laps.items[i] - self.laps.items[i - 1]);
        }

        return laps;
    }

    pub fn total(self: *Stopwatch) [8]u8 {
        return formatPeriod(self.secs);
    }

    pub fn start(self: *Stopwatch) StopwatchError!void {
        if (self.state == .running) return StopwatchError.AlreadyRunning;
        self.state = .running;
    }

    pub fn stop(self: *Stopwatch) StopwatchError!void {
        if (self.state != .running) return StopwatchError.NotRunning;
        self.state = .stopped;
    }

    pub fn reset(self: *Stopwatch) StopwatchError!void {
        if (self.state != .stopped) return StopwatchError.NotStopped;
        self.state = .ready;
        self.secs = 0;
        self.laps.clearAndFree(self.allocator);
    }

    pub fn advanceTime(self: *Stopwatch, by: []const u8) !void {
        if (self.state != .running) return;

        const hours = try std.fmt.parseInt(usize, by[0..2], 10);
        const minutes = try std.fmt.parseInt(usize, by[3..5], 10);
        const secs = try std.fmt.parseInt(usize, by[6..8], 10);

        self.secs += hours * 3600 + minutes * 60 + secs;
    }

    pub fn lap(self: *Stopwatch) (mem.Allocator.Error || StopwatchError)!void {
        if (self.state != .running) return StopwatchError.NotRunning;
        try self.laps.append(self.allocator, self.secs);
    }

    fn formatPeriod(seconds: usize) [8]u8 {
        const hours = seconds / 3600;
        const minutes = (seconds % 3600) / 60;
        const secs = seconds % 60;

        var time: [8]u8 = undefined;
        _ = std.fmt.bufPrint(&time, "{d:0>2}:{d:0>2}:{d:0>2}", .{ hours, minutes, secs }) catch unreachable;
        return time;
    }
};
