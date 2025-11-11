const std = @import("std");

const level = 20;

fn debugEnabled(string: []const u8) void {
    std.debug.print("{s}\n", .{string});
}

fn debugDisabled(string: []const u8) void {
    // Do nothing
    _ = string;
}

const debug = if (level >= 10) debugEnabled else debugDisabled;

pub fn main() void {
    debug("Hello, debug!");
}
