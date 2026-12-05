const std = @import("std");
const testing = std.testing;

const year2026 = @import("2026/04/solution.zig");

pub fn main(init: std.process.Init) !void {

    try year2026.execute(init.io, init.gpa);
}

test {
    testing.refAllDecls(@This());
}
