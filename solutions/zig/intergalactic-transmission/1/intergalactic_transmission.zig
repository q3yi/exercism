const std = @import("std");
const mem = std.mem;

pub const TransmissionError = error{
    WrongParity,
};

pub fn transmitSequence(allocator: mem.Allocator, message: []const u8) mem.Allocator.Error![]u8 {
    var encoded: std.ArrayList(u8) = .empty;
    defer encoded.deinit(allocator);

    var reader: std.Io.Reader = .fixed(message);
    var bit_reader: BitReader = .init(&reader);

    var buf: u8 = 0;
    var ones: u3 = 0;
    var count: u3 = 0;
    while (bit_reader.takeBit()) |bit| {
        if (bit == 1) {
            buf |= @as(u8, 1) << (7 - count);
            ones += 1;
        }
        count += 1;

        if (count == 7) {
            buf |= if (ones % 2 == 1) 1 else 0;
            count = 0;
            ones = 0;
            try encoded.append(allocator, buf);
            buf = 0;
        }
    } else |err| switch (err) {
        error.EndOfStream => {},
        error.ReadFailed => unreachable,
    }

    if (count != 0) {
        buf |= if (ones % 2 == 1) 1 else 0;
        try encoded.append(allocator, buf);
    }

    return encoded.toOwnedSlice(allocator);
}

pub fn decodeMessage(allocator: mem.Allocator, message: []const u8) (mem.Allocator.Error || TransmissionError)![]u8 {
    var decoded: std.ArrayList(u8) = .empty;
    defer decoded.deinit(allocator);

    var reader: std.Io.Reader = .fixed(message);
    var bit_reader: BitReader = .init(&reader);

    var buf: u8 = 0;
    var buf_idx: u3 = 0;
    var ones: u4 = 0;
    var count: u3 = 0;
    while (bit_reader.takeBit()) |bit| {
        count +%= 1;
        ones += if (bit == 1) 1 else 0;
        if (count == 0) { // parity bit
            if (ones % 2 == 1) return TransmissionError.WrongParity;
            ones = 0;
            continue;
        }

        buf |= @as(u8, bit) << (7 - buf_idx);
        buf_idx +%= 1;
        if (buf_idx == 0) {
            try decoded.append(allocator, buf);
            buf = 0;
        }
    } else |err| switch (err) {
        error.EndOfStream => {},
        error.ReadFailed => unreachable,
    }

    return decoded.toOwnedSlice(allocator);
}

const BitReader = struct {
    reader: *std.Io.Reader,
    buf_byte: u8 = undefined,
    bit_idx: u3 = 0,

    const Self = @This();

    pub fn init(reader: *std.Io.Reader) Self {
        return .{ .reader = reader };
    }

    pub fn takeBit(self: *Self) !u1 {
        if (self.bit_idx == 0) {
            self.buf_byte = try self.reader.takeByte();
        }

        const bit: u1 = if (self.buf_byte & @as(u8, 1) << (7 - self.bit_idx) != 0) 1 else 0;
        self.bit_idx +%= 1;

        return bit;
    }
};
