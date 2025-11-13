pub const BufferError = error{BufferOverflow};

pub fn CircularBuffer(comptime T: type, comptime capacity: usize) type {
    return struct {
        const Self = @This();

        buf: [capacity]T = undefined,
        cap: usize = capacity,
        start: usize = 0,
        len: usize = 0,

        /// Initializes a CircularBuffer
        pub fn init() Self {
            return .{};
        }

        /// Discards all items in the buffer.
        pub fn clear(self: *Self) void {
            self.start = 0;
            self.len = 0;
        }

        /// Extracts the oldest item from the buffer.
        pub fn read(self: *Self) ?T {
            if (self.len == 0) return null;
            defer {
                self.len -= 1;
                self.start = (self.start + 1) % self.cap;
            }
            return self.buf[self.start];
        }

        /// Write `item` into the buffer.
        pub fn write(self: *Self, item: T) BufferError!void {
            const next = (self.start + self.len) % self.cap;
            if (self.len != 0 and next == self.start) return BufferError.BufferOverflow;

            self.buf[next] = item;
            self.len += 1;
        }

        /// Write `item` into the buffer, replacing the oldest item if necessary.
        pub fn overwrite(self: *Self, item: T) void {
            self.write(item) catch {
                self.buf[self.start] = item;
                self.start = (self.start + 1) % self.cap;
            };
        }
    };
}
