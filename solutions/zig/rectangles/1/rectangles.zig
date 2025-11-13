/// Returns the number of rectangles in the ASCII diagram `strings`.
const Point = struct { x: usize, y: usize };

pub fn rectangles(strings: []const []const u8) usize {
    var total: usize = 0;
    for (strings, 0..) |row, i| {
        for (row, 0..) |ch, j| {
            if (ch == '+') {
                total += countLeft(strings, .{ .x = i, .y = j });
            }
        }
    }
    return total;
}

fn countLeft(strings: []const []const u8, left_top: Point) usize {
    var total: usize = 0;
    for (left_top.x + 1..strings.len) |x| {
        switch (strings[x][left_top.y]) {
            '|' => continue,
            '+' => total += countBottom(strings, left_top, .{ .x = x, .y = left_top.y }),
            else => break,
        }
    }
    return total;
}

fn countBottom(strings: []const []const u8, left_top: Point, left_bottom: Point) usize {
    var total: usize = 0;
    for (left_bottom.y + 1..strings[left_bottom.x].len) |y| {
        switch (strings[left_bottom.x][y]) {
            '-' => continue,
            '+' => total += if (validateTopRight(strings, left_top, .{ .x = left_bottom.x, .y = y })) 1 else 0,
            else => break,
        }
    }
    return total;
}

fn validateTopRight(strings: []const []const u8, left_top: Point, right_bottom: Point) bool {
    const right_top: Point = .{ .x = left_top.x, .y = right_bottom.y };

    if (right_top.y >= strings[right_top.x].len) return false;
    for (left_top.y..right_top.y + 1) |y| {
        const ch = strings[left_top.x][y];
        if (ch != '-' and ch != '+') return false;
    }

    for (left_top.x..right_bottom.x + 1) |x| {
        if (right_bottom.y >= strings[x].len) return false;
        const ch = strings[x][right_bottom.y];
        if (ch != '|' and ch != '+') return false;
    }

    return true;
}
