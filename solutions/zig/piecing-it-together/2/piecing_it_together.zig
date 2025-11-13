const std = @import("std");

pub const PuzzleError = error{
    InsufficientData,
    ContradictoryData,
};

pub const Format = enum {
    portrait,
    square,
    landscape,
};

pub const PartialInformation = struct {
    pieces: ?u30 = null, //
    border: ?u30 = null, //
    inside: ?u30 = null, //
    rows: ?u30 = null, //
    columns: ?u30 = null, //
    aspectRatio: ?f64 = null, //
    format: ?Format = null, //
};

pub const FullInformation = struct {
    pieces: u30, //
    border: u30, //
    inside: u30, //
    rows: u30, //
    columns: u30, //
    aspectRatio: f64, //
    format: Format, //
};

pub fn jigsawData(puzzle: PartialInformation) PuzzleError!FullInformation {
    const limit: usize = 400;
    var full: ?FullInformation = null;

    for (1..limit) |rows| {
        for (1..limit) |columns| {
            const candidate = buildFull(@intCast(rows), @intCast(columns));

            if (matchPuzzle(puzzle, candidate)) {
                if (full != null) return PuzzleError.InsufficientData;
                full = candidate;
            }
        }
    }

    return full orelse PuzzleError.ContradictoryData;
}

fn buildFull(rows: u30, columns: u30) FullInformation {
    const pieces = rows * columns;
    const border = if (rows == 1 or columns == 1) pieces else rows * 2 + 2 * (columns - 2);
    const inside = pieces - border;
    const aspect_ratio = @as(f64, @floatFromInt(columns)) / @as(f64, @floatFromInt(rows));
    const format: Format = if (rows > columns) .portrait else if (rows < columns) .landscape else .square;

    return .{
        .pieces = pieces,
        .border = border,
        .inside = inside,
        .rows = rows,
        .columns = columns,
        .aspectRatio = aspect_ratio,
        .format = format,
    };
}

fn matchPuzzle(puzzle: PartialInformation, full: FullInformation) bool {
    if (puzzle.pieces != null and puzzle.pieces != full.pieces) return false;
    if (puzzle.border != null and puzzle.border != full.border) return false;
    if (puzzle.inside != null and puzzle.inside != full.inside) return false;
    if (puzzle.rows != null and puzzle.rows != full.rows) return false;
    if (puzzle.columns != null and puzzle.columns != full.columns) return false;
    if (puzzle.aspectRatio != null and puzzle.aspectRatio != full.aspectRatio) return false;
    if (puzzle.format != null and puzzle.format != full.format) return false;

    return true;
}
