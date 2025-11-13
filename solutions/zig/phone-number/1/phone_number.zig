pub fn clean(phrase: []const u8) ?[10]u8 {
    if (phrase.len < 10) return null;

    var cleaned: [10]u8 = undefined;
    var idx: usize = 0;
    var contry_code_exists = false;
    for (phrase) |char| {
        switch (char) {
            '1' => {
                if (idx == 0 and !contry_code_exists) {
                    contry_code_exists = true;
                    continue;
                } else {
                    return null;
                }
                if (idx == 3 or idx == 10) return null;
                cleaned[idx] = char;
                idx += 1;
            },
            '0' => {
                if (idx == 0 or idx == 3 or idx == 10) return null;
                cleaned[idx] = char;
                idx += 1;
            },
            '2'...'9' => {
                if (idx == 10) return null;
                cleaned[idx] = char;
                idx += 1;
            },
            '+', '(' => if (idx == 0) continue else return null,
            '-', '.', ')' => if (idx != 0) continue else return null,
            ' ' => continue,
            else => return null,
        }
    }

    return if (idx == 10) cleaned else null;
}
