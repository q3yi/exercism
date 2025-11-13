const std = @import("std");

pub fn isValidIsbn10(s: []const u8) bool {
    if (s.len == 0) return false;

    var checksum: usize = 0;
    var factor: usize = 10;
    for (s) |ch| {
        switch (ch) {
            '0'...'9' => {
                if (factor == 0) return false;

                checksum += (ch - '0') * factor;
                factor -= 1;
            },
            'x', 'X' => {
                if (factor != 1) return false;

                checksum += 10;
                factor -= 1;
            },
            '-', ' ' => continue,
            else => return false,
        }
    }

    return factor == 0 and checksum % 11 == 0;
}
