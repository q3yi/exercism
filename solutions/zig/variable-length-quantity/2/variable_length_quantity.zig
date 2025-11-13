const std = @import("std");
const mem = std.mem;

pub const DecodeError = error{
    IncompleteSequence,
};

const flag_bit: u8 = 1 << 7;

pub fn encode(allocator: mem.Allocator, integers: []const u32) mem.Allocator.Error![]u8 {
    var encoded: std.ArrayList(u8) = .empty;
    errdefer encoded.deinit(allocator);

    for (integers) |int| {
        var x = int;
        var buf: [5]u8 = undefined;
        buf[4] = @as(u7, @truncate(x));
        var i: usize = 4;
        x = x >> 7;
        while (x != 0) : (x = x >> 7) {
            i -= 1;
            buf[i] = @as(u7, @truncate(x)) | flag_bit;
        }
        for (buf[i..]) |e| try encoded.append(allocator, e);
    }

    return encoded.toOwnedSlice(allocator);
}

pub fn decode(allocator: mem.Allocator, integers: []const u8) (mem.Allocator.Error || DecodeError)![]u32 {
    var decoded: std.ArrayList(u32) = .empty;
    errdefer decoded.deinit(allocator);

    var waited = false;
    var int: u32 = 0;
    for (integers) |x| {
        if (x & flag_bit == 0) {
            int = (int << 7) | x;
            try decoded.append(allocator, int);
            int = 0;
            waited = false;
        } else {
            int = (int << 7) | (x & 0x7F);
            waited = true;
        }
    }

    if (waited) return DecodeError.IncompleteSequence;

    return decoded.toOwnedSlice(allocator);
}

