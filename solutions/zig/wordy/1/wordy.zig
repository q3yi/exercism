const std = @import("std");
const mem = std.mem;

pub const ArgumentError = error{
    UnsupportedQuestion,
    SyntaxError,
    DivisionByZero,
};

const Operator = enum { plus, minus, multiple, divide };

const State = union(enum) {
    not_begin,
    begin,
    num: i32,
    operation: struct { op: Operator, left: i32 },
    end: i32,
};

const Stream = std.mem.TokenIterator(u8, .any);

pub fn answer(question: []const u8) ArgumentError!i32 {
    var iter = std.mem.tokenizeAny(u8, question, " ?");

    const state: State = .not_begin;
    return loop: switch (state) {
        .not_begin => {
            if (!try expectWord(&iter, "What")) break :loop ArgumentError.UnsupportedQuestion;
            if (!try expectWord(&iter, "is")) break :loop ArgumentError.SyntaxError;
            continue :loop .begin;
        },
        .begin => {
            const num = try expectNum(&iter);
            continue :loop .{ .num = num };
        },
        .num => |num| {
            const operator = try expectOperatorOrNull(&iter) orelse continue :loop .{ .end = num };
            continue :loop .{ .operation = .{ .op = operator, .left = num } };
        },
        .operation => |op| {
            const right = try expectNum(&iter);
            const value = switch (op.op) {
                .plus => op.left + right,
                .minus => op.left - right,
                .multiple => op.left * right,
                .divide => if (right != 0) @divTrunc(op.left, right) else break :loop ArgumentError.DivisionByZero,
            };
            continue :loop .{ .num = value };
        },
        .end => |value| break :loop value,
    };
}

fn expectWord(stream: *Stream, expect: []const u8) ArgumentError!bool {
    const token = stream.next() orelse return ArgumentError.SyntaxError;
    return mem.eql(u8, token, expect);
}

fn expectNum(stream: *Stream) ArgumentError!i32 {
    const num = stream.next() orelse return ArgumentError.SyntaxError;
    return std.fmt.parseInt(i32, num, 10) catch return ArgumentError.SyntaxError;
}

fn expectOperatorOrNull(stream: *Stream) ArgumentError!?Operator {
    const token = stream.next() orelse return null;

    const is_digits = for (token) |ch| {
        if (ch != '-' and !std.ascii.isDigit(ch)) break false;
    } else true;

    if (is_digits) return ArgumentError.SyntaxError;

    if (mem.eql(u8, token, "plus")) {
        return .plus;
    } else if (mem.eql(u8, token, "minus")) {
        return .minus;
    } else if (mem.eql(u8, token, "multiplied")) {
        if (!try expectWord(stream, "by")) return ArgumentError.SyntaxError;
        return .multiple;
    } else if (mem.eql(u8, token, "divided")) {
        if (!try expectWord(stream, "by")) return ArgumentError.SyntaxError;
        return .divide;
    } else return ArgumentError.UnsupportedQuestion;
}
