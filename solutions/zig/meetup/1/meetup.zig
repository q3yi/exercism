const std = @import("std");

pub const Month = enum {
    january,
    february,
    march,
    april,
    may,
    june,
    july,
    august,
    september,
    october,
    november,
    december,
};

pub const Week = enum {
    first,
    second,
    third,
    fourth,
    teenth,
    last,
};

pub const DayOfWeek = enum {
    saturday,
    sunday,
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
};

pub fn meetup(year: u12, month: Month, week: Week, day_of_week: DayOfWeek) [10]u8 {
    const day: usize = blk: switch (week) {
        .first => getNthWeekday(year, month, day_of_week, 1, 1),
        .second => getNthWeekday(year, month, day_of_week, 1, 2),
        .third => getNthWeekday(year, month, day_of_week, 1, 3),
        .fourth => getNthWeekday(year, month, day_of_week, 1, 4),
        .teenth => getNthWeekday(year, month, day_of_week, 13, 1),
        .last => {
            const day = daysInMonth(year, month);
            const last_weekday = zellerCongruence(year, @intFromEnum(month) + 1, day);
            if (@intFromEnum(last_weekday) >= @intFromEnum(day_of_week)) {
                break :blk day - @intFromEnum(last_weekday) + @intFromEnum(day_of_week);
            }
            break :blk day - 7 + @intFromEnum(day_of_week) - @intFromEnum(last_weekday);
        },
    };

    var date: [10]u8 = undefined;
    _ = std.fmt.bufPrint(&date, "{d:4}-{d:0>2}-{d:0>2}", .{ year, @intFromEnum(month) + 1, day }) catch unreachable;
    return date;
}

fn getNthWeekday(year: u32, month: Month, target: DayOfWeek, from_day: u16, nth: u16) usize {
    std.debug.assert(nth <= 4);
    const first_weekday = zellerCongruence(year, @intFromEnum(month) + 1, from_day);
    const tgt: usize = @intFromEnum(target);
    const fw: usize = @intFromEnum(first_weekday);
    const delta = if (tgt >= fw) tgt - fw else tgt + 7 - fw;

    return if (nth == 1) from_day + delta else from_day + delta + (nth - 1) * 7;
}

fn zellerCongruence(year: u32, month: u32, date: u32) DayOfWeek {
    const m = if (month < 3) month + 12 else month;
    const y = if (month < 3) year - 1 else year;
    const j = y / 100;
    const k = y % 100;
    const h = (date + (13 * (m + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7;

    return @enumFromInt(h);
}

inline fn isLeapYear(year: u32) bool {
    return ((year % 4 == 0) and (year % 100 != 0)) or (year % 400 == 0);
}

inline fn daysInMonth(year: u32, month: Month) u32 {
    return switch (month) {
        .january, .march, .may, .july, .august, .october, .december => 31,
        .april, .june, .september, .november => 30,
        .february => if (isLeapYear(year)) 29 else 28,
    };
}
