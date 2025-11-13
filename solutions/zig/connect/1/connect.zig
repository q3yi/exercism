const std = @import("std");
const mem = std.mem;

const Direction = enum { top_down, left_right };

pub fn winner(allocator: mem.Allocator, board: []const []const u8) mem.Allocator.Error!u8 {
    var visited = try allocator.alloc([]bool, board.len);
    defer allocator.free(visited);
    for (0..visited.len) |i| {
        visited[i] = allocator.alloc(bool, board[i].len) catch |e| {
            for (0..i) |j| allocator.free(visited[j]);
            return e;
        };
        @memset(visited[i], false);
    }
    defer for (visited) |x| allocator.free(x);

    const o_win = for (0..board[0].len) |j| {
        if (board[0][j] == 'O' and dfs(board, &visited, 0, j, 'O', .top_down)) break true;
    } else false;

    for (0..visited.len) |i| @memset(visited[i], false);

    const x_win = for (0..board.len) |i| {
        if (board[i][i] == 'X' and dfs(board, &visited, i, i, 'X', .left_right)) break true;
    } else false;

    if (o_win) return 'O';
    if (x_win) return 'X';
    return '.';
}

const offsets = [_][2]isize{ .{ -1, -1 }, .{ -1, 1 }, .{ 0, -2 }, .{ 0, 2 }, .{ 1, -1 }, .{ 1, 1 } };

fn dfs(board: []const []const u8, visited: *[][]bool, i: usize, j: usize, ch: u8, direction: Direction) bool {
    if (board[i][j] != ch) return false;
    if (visited.*[i][j]) return false;

    if (direction == .top_down and i + 1 == board.len) return true;
    if (direction == .left_right and j + 1 == board[i].len) return true;

    visited.*[i][j] = true;
    var flag = false;
    for (offsets) |offset| {
        const ii: isize = @as(isize, @intCast(i)) + offset[0];
        const jj: isize = @as(isize, @intCast(j)) + offset[1];

        if (ii >= 0 and jj >= ii and ii < board.len and jj < board[@intCast(ii)].len) {
            flag = dfs(board, visited, @intCast(ii), @intCast(jj), ch, direction);
        }

        if (flag) return true;
    }

    return false;
}
