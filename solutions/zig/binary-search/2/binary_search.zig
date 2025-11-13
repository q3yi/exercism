// Take a look at the tests, you might have to change the function arguments

pub fn binarySearch(comptime T: type, target: T, items: []const T) ?usize {
    if (items.len == 0) return null;

    var left: usize = 0;
    var right = items.len;

    while (left < right) {
        const mid = (left + right) / 2;
        if (items[mid] == target) return mid;
        if (items[mid] < target) {
            left = mid + 1;
        } else {
            right = mid;
        }
    } else return null;
}
