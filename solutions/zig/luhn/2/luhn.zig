pub fn isValid(s: []const u8) bool {
    var sum: usize = 0;
    var digits: usize = 0;
    var i = s.len;

    while (i > 0) : (i -= 1) {
        switch (s[i - 1]) {
            '0'...'9' => {
                digits += 1;
                const val = s[i - 1] - '0';
                if (digits % 2 == 0) {
                    sum += if (val * 2 > 9) val * 2 - 9 else val * 2;
                } else sum += val;
            },
            ' ' => continue,
            else => return false,
        }
    }

    return digits > 1 and sum % 10 == 0;
}
