// Please implement the `ComputationError.IllegalArgument` error.
pub const ComputationError = error{IllegalArgument};

pub fn steps(number: usize) anyerror!usize {
    if (number == 0) return ComputationError.IllegalArgument;

    var step: usize = 0;
    var num = number;
    while (num != 1) : (num = if (num % 2 == 0) num / 2 else 3 * num + 1) {
        step += 1;
    }

    return step;
}
