pub const DnaError = error{ EmptyDnaStrands, UnequalDnaStrands };

pub fn compute(first: []const u8, second: []const u8) DnaError!usize {
    if (first.len == 0 or second.len == 0) return DnaError.EmptyDnaStrands;
    if (first.len != second.len) return DnaError.UnequalDnaStrands;

    var diff: usize = 0;
    for (first, second) |ch1, ch2| {
        if (ch1 != ch2) diff += 1;
    }

    return diff;
}
