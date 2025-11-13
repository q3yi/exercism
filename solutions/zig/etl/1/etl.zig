const std = @import("std");
const mem = std.mem;

const EltHashMap = std.AutoHashMap(u8, i5);

pub fn transform(allocator: mem.Allocator, legacy: std.AutoHashMap(i5, []const u8)) mem.Allocator.Error!std.AutoHashMap(u8, i5) {
    var actual = EltHashMap.init(allocator);
    errdefer actual.deinit();

    var iter = legacy.iterator();
    while (iter.next()) |entry| {
        const score = entry.key_ptr.*;
        for (entry.value_ptr.*) |ch| {
            const e = try actual.getOrPutValue(std.ascii.toLower(ch), 0);
            e.value_ptr.* += score;
        }
    }

    return actual;
}
