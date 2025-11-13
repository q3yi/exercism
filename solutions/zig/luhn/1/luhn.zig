pub fn isValid(s: []const u8) bool {
    if (s.len <= 1) return false;

    var is_odd = false;
    var sum: usize = 0;
    var zeros: usize = 0;
    var i = s.len;

    while (i > 0) : (i -= 1) {
        switch (s[i - 1]) {
            '0' => {
                is_odd = !is_odd;
                zeros += 1;
            },
            '1'...'9' => {
                const val = s[i - 1] - '0';
                if (is_odd) {
                    sum += if (val * 2 > 9) val * 2 - 9 else val * 2;
                } else sum += val;

                is_odd = !is_odd;
            },
            ' ' => continue,
            else => return false,
        }
    }

    return (zeros != 1 and sum == 0) or (sum != 0 and sum % 10 == 0);
}
