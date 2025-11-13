pub const GameState = enum {
    win,
    draw,
    ongoing,
    impossible,
};

pub fn gameState(board: []const []const u8) GameState {
    var x_count: usize = 0;
    var o_count: usize = 0;
    var x_win: usize = 0;
    var o_win: usize = 0;

    for (0..3) |row| {
        for (board[row], 0..) |ch, col| {
            if (row == 0 and col == 0) {
                const win: usize = if (ch == board[1][1] and ch == board[2][2]) 1 else 0;
                if (ch == 'X') x_win += win;
                if (ch == 'O') o_win += win;
            }

            if (row == 0) {
                const win: usize = if (ch == board[1][col] and ch == board[2][col]) 1 else 0;
                if (ch == 'X') x_win += win;
                if (ch == 'O') o_win += win;
            }

            if (col == 0) {
                const win: usize = if (ch == board[row][1] and ch == board[row][2]) 1 else 0;
                if (ch == 'X') x_win += win;
                if (ch == 'O') o_win += win;
            }

            if (row == 2 and col == 0) {
                const win: usize = if (ch == board[1][1] and ch == board[0][2]) 1 else 0;
                if (ch == 'X') x_win += win;
                if (ch == 'O') o_win += win;
            }

            x_count += if (ch == 'X') 1 else 0;
            o_count += if (ch == 'O') 1 else 0;
        }
    }

    if (x_win != 0 and o_win != 0) return .impossible;
    if (o_count > x_count or o_count + 1 < x_count) return .impossible;
    if (x_win + o_win == 0 and x_count != 5) return .ongoing;
    if (x_win + o_win == 0 and x_count == 5) return .draw;
    if (x_win > 0) return .win;
    if (o_win > 0) return .win;

    return .impossible;
}
