const std = @import("std");

pub const Relation = enum {
    equal,
    sublist,
    superlist,
    unequal,
};

pub fn compare(list_one: []const i32, list_two: []const i32) Relation {
    if (list_one.len == list_two.len) {
        return if (isEqual(list_one, list_two)) .equal else .unequal;
    } else if (list_one.len > list_two.len) {
        return if (isSublist(list_two, list_one)) .superlist else .unequal;
    } else {
        return if (isSublist(list_one, list_two)) .sublist else .unequal;
    }
}

fn isSublist(list_a: []const i32, list_b: []const i32) bool {
    std.debug.assert(list_a.len < list_b.len);

    if (list_a.len == 0) return true;

    return std.mem.containsAtLeast(i32, list_b, 1, list_a);
}

fn isEqual(list_a: []const i32, list_b: []const i32) bool {
    std.debug.assert(list_a.len == list_b.len);

    for (list_a, list_b) |a, b| {
        if (a != b) return false;
    }

    return true;
}
