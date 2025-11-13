const std = @import("std");
const mem = std.mem;

pub fn isBalanced(allocator: mem.Allocator, s: []const u8) !bool {
    var stack = try allocator.alloc(u8, s.len);
    defer allocator.free(stack);

    var top: usize = 0;
    for (s) |ch| {
        switch (ch) {
            '(' => {
                stack[top] = ')';
                top += 1;
            },
            '[' => {
                stack[top] = ']';
                top += 1;
            },
            '{' => {
                stack[top] = '}';
                top += 1;
            },
            ')', ']', '}' => {
                if (top == 0 or stack[top - 1] != ch) return false;
                top -= 1;
            },
            else => continue,
        }
    }

    return top == 0;
}
