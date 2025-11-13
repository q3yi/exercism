const std = @import("std");
const mem = std.mem;

pub const DecodeError = error{
    IncompleteSequence,
};

const flag_bit: u8 = 1 << 7;

pub fn encode(allocator: mem.Allocator, integers: []const u32) mem.Allocator.Error![]u8 {
    var encoded: std.ArrayList(u8) = .empty;
    errdefer encoded.deinit(allocator);

    for (integers) |x| {
        var xx = x;
        var temp: [5]u8 = undefined;
        temp[4] = @as(u7, @truncate(xx));
        var i: usize = 4;
        while (true) {
            xx = xx >> 7;
            if (xx == 0) break;
            i -= 1;
            temp[i] = @as(u7, @truncate(xx)) | flag_bit;
        }
        for (temp[i..]) |e| try encoded.append(allocator, e);
    }

    return encoded.toOwnedSlice(allocator);
}

pub fn decode(allocator: mem.Allocator, integers: []const u8) (mem.Allocator.Error || DecodeError)![]u32 {
    if (integers.len == 0) return &.{};

    if (integers[integers.len - 1] & flag_bit == flag_bit) return DecodeError.IncompleteSequence;

    var decoded: std.ArrayList(u32) = .empty;
    errdefer decoded.deinit(allocator);

    var i: usize = 0;
    while (i < integers.len) : (i += 1) {
        var dec: u32 = 0;
        while (i < integers.len) : (i += 1) {
            const x = integers[i];
            if (x & flag_bit == 0) {
                dec = (dec << 7) | x;
                try decoded.append(allocator, dec);
                break;
            } else {
                dec = (dec << 7) | (x & 0x7F);
            }
        }
    }

    return decoded.toOwnedSlice(allocator);
}
