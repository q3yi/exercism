const ascii = @import("std").ascii;

const MsgType = enum { question, yelling, yelled_question, words, empty, other };

pub fn response(s: []const u8) []const u8 {
    var msg: MsgType = .empty;

    for (s) |ch| {
        msg = switch (ch) {
            'a'...'z' => .words,
            'A'...'Z' => switch (msg) {
                .words => .words,
                else => if (ascii.isUpper(ch)) .yelling else .words,
            },
            // ascii.whitespace
            ' ', '\t'...'\r' => switch (msg) {
                .empty => .empty,
                else => msg,
            },
            '?' => switch (msg) {
                .yelling => .yelled_question,
                else => .question,
            },
            else => switch (msg) {
                .empty => .other,
                else => msg,
            },
        };
    }

    return switch (msg) {
        .question => "Sure.",
        .yelling => "Whoa, chill out!",
        .yelled_question => "Calm down, I know what I'm doing!",
        .empty => "Fine. Be that way!",
        .words, .other => "Whatever.",
    };
}
