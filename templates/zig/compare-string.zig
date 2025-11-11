const std = @import("std");

pub fn main() void {
    const string1: []const u8 = "This is a string";
    const string2: []const u8 = "This is a string";
    // This is the part that interests you.
    if (std.mem.eql(u8, string1, string2)) {
        std.debug.print("The strings are equal.\n", .{});
    } else {
        std.debug.print("The strings are not equal.\n", .{});
    }
    return;
}
