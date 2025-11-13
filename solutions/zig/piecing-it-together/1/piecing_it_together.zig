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
    if (puzzle.pieces) |pieces| {
        const full = piecesKnown(puzzle, pieces);
        if (full != PuzzleError.InsufficientData) return full;
    }

    if (puzzle.border) |border| {
        if (puzzle.inside) |inside| {
            const full = piecesKnown(puzzle, border + inside);
            if (full != PuzzleError.InsufficientData) return full;
        }

        if (puzzle.rows) |rows| {
            if (rows == border) return fromRowAndCol(puzzle, rows, 1);
            if (2 * rows > border) return PuzzleError.ContradictoryData;
            const columns = (border - 2 * rows + 4) / 2;
            return fromRowAndCol(puzzle, rows, columns);
        }

        if (puzzle.columns) |columns| {
            if (columns == border) return fromRowAndCol(puzzle, 1, columns);
            const rows = (border - 2 * columns + 4) / 2;
            return fromRowAndCol(puzzle, rows, columns);
        }
    }

    return PuzzleError.InsufficientData;
}

fn piecesKnown(puzzle: PartialInformation, pieces: u30) PuzzleError!FullInformation {
    if (puzzle.rows) |rows| return fromRowAndCol(puzzle, rows, pieces / rows);
    if (puzzle.columns) |columns| return fromRowAndCol(puzzle, pieces / columns, columns);

    if (puzzle.aspectRatio) |aspect_ratio| {
        const rows: u30 = @intFromFloat(@sqrt(@as(f64, @floatFromInt(pieces)) / aspect_ratio));
        const columns: u30 = @intFromFloat(@as(f64, @floatFromInt(rows)) * aspect_ratio);
        return fromRowAndCol(puzzle, rows, columns);
    }

    if ((puzzle.border == pieces or puzzle.inside == 0) and puzzle.format != null) {
        return if (puzzle.format == .portrait) fromRowAndCol(puzzle, pieces, 1) else fromRowAndCol(puzzle, 1, pieces);
    }

    if (puzzle.format == .square) {
        const rows: u30 = std.math.sqrt(pieces);
        return fromRowAndCol(puzzle, rows, rows);
    }

    return PuzzleError.InsufficientData;
}

fn fromRowAndCol(puzzle: PartialInformation, rows: u30, columns: u30) PuzzleError!FullInformation {
    const pieces = rows * columns;
    const border = if (rows == 1 or columns == 1) pieces else rows * 2 + 2 * (columns - 2);
    const inside = pieces - border;
    const aspect_ratio = @as(f64, @floatFromInt(columns)) / @as(f64, @floatFromInt(rows));
    const format: Format = if (rows > columns) .portrait else if (rows < columns) .landscape else .square;

    if (puzzle.pieces != null and puzzle.pieces != pieces) return PuzzleError.ContradictoryData;
    if (puzzle.border != null and puzzle.border != border) return PuzzleError.ContradictoryData;
    if (puzzle.inside != null and puzzle.inside != inside) return PuzzleError.ContradictoryData;
    if (puzzle.rows != null and puzzle.rows != rows) return PuzzleError.ContradictoryData;
    if (puzzle.columns != null and puzzle.columns != columns) return PuzzleError.ContradictoryData;
    if (puzzle.aspectRatio != null and puzzle.aspectRatio != aspect_ratio) return PuzzleError.ContradictoryData;
    if (puzzle.format != null and puzzle.format != format) return PuzzleError.ContradictoryData;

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
