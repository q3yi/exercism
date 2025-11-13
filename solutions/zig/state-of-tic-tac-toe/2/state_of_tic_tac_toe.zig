const std = @import("std");

pub const GameState = enum {
    win,
    draw,
    ongoing,
    impossible,
};

const Bitset = std.bit_set.IntegerBitSet(9);

pub fn gameState(board: []const []const u8) GameState {
    var x_set = Bitset.initEmpty();
    var o_set = Bitset.initEmpty();

    for (0..3) |row| {
        for (board[row], 0..) |ch, col| {
            switch (ch) {
                'X' => x_set.set(row * 3 + col),
                'O' => o_set.set(row * 3 + col),
                ' ' => {},
                else => return .impossible,
            }
        }
    }

    const x_win = isWinning(x_set);
    const o_win = isWinning(o_set);
    const x_count = x_set.count();
    const o_count = o_set.count();

    if (x_win and o_win) return .impossible;
    if (o_count > x_count or o_count + 1 < x_count) return .impossible;
    if (!x_win and !o_win and x_count != 5) return .ongoing;
    if (!x_win and !o_win and x_count == 5) return .draw;
    if (x_win) return .win;
    if (o_win) return .win;

    return .impossible;
}

const win_mask = [_]u9{
    0b111000000, 0b000111000, 0b000000111,
    0b100100100, 0b010010010, 0b001001001,
    0b100010001, 0b001010100,
};

fn isWinning(set: Bitset) bool {
    return for (win_mask) |mask| {
        if (mask & set.mask == mask) return true;
    } else false;
}
