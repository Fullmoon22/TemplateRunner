const std = @import("std");
const yazap = @import("yazap");
const log = std.log;

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    var app = yazap.App.init(allocator, "tr", "My custom Zig Template Runner");
    defer app.deinit();

    // Adding commands
    var tr = app.rootCommand();

    //try tr.addArg(yazap.Arg.positional("LANGUAGE", "Language: Specify the language you want the templates for.", 1));
    //try tr.addArg(
    //yazap.Arg.booleanOption("version", 'v', "Check the version of Template Runner."),
    //);

    // zig command
    var zig_cmd = app.createCommand("zig", "Create a new Zig project.");

    try zig_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new Zig project with default templates"));

    try tr.addSubcommand(zig_cmd);

    // Checking and executing commands
    // Get the parse result.
    const matches = try app.parseProcess();

    if (matches.containsArg("version")) {
        std.debug.print("Template Runner version: v0.1.0", .{});
        return;
    }

    //if (matches.getSingleValue("LANGUAGE")) |f| {
    //std.debug.print("You chose the language {s}\n", .{f});
    //return;
    //}

    // zig command
    if (matches.subcommandMatches("zig")) |zig_cmd_matches| {
        if (zig_cmd_matches.containsArg("default")) {
            std.debug.print("Let's create a new Zig project with default templates. <default>\n", .{});
            return;
        } else {
            std.debug.print("Let's create a new Zig project. <no args>\n", .{});
        }
        return;
    }
}
