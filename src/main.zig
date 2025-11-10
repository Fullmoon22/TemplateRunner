const std = @import("std");
const yazap = @import("yazap");
const log = std.log;

const allocator = std.heap.page_allocator;

const DirOrPath = union(enum) {
    dir: std.fs.Dir,
    path: []u8,
};

pub fn main() !void {
    log.defaultLog(std.log.Level.info, .default, "", .{});

    var app = yazap.App.init(allocator, "tr", "My custom Zig Template Runner");
    defer app.deinit();

    // Adding commands
    var tr = app.rootCommand();

    //try tr.addArg(yazap.Arg.positional("LANGUAGE", "Language: Specify the language you want the templates for.", 1));
    //try tr.addArg(
    //yazap.Arg.booleanOption("version", 'v', "Check the version of Template Runner."),
    //);

    // -----------------------------------------------------------------------
    // COMMANDS
    // -----------------------------------------------------------------------

    // zig command
    var zig_cmd = app.createCommand("zig", "Create a new Zig project.");

    try zig_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new Zig project with default templates."));

    try tr.addSubcommand(zig_cmd);

    // nix command
    var nix_cmd = app.createCommand("nix", "Create a new Nix project.");

    try nix_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new Nix project with default templates. "));

    try tr.addSubcommand(nix_cmd);

    // python command
    var python_cmd = app.createCommand("python", "Create a new Python project.");

    try python_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new Python project with default templates. "));

    try tr.addSubcommand(python_cmd);

    // svelte command
    var svelte_cmd = app.createCommand("svelte", "Create a new svelte project.");

    try svelte_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new svelte project with default templates. "));

    try tr.addSubcommand(svelte_cmd);

    // bash command
    var bash_cmd = app.createCommand("bash", "Create a new bash project.");

    try bash_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new bash project with default templates. "));

    try tr.addSubcommand(bash_cmd);

    // lua command
    var lua_cmd = app.createCommand("lua", "Create a new lua project.");

    try lua_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new lua project with default templates. "));

    try tr.addSubcommand(lua_cmd);

    // elixir command
    var elixir_cmd = app.createCommand("elixir", "Create a new elixir project.");

    try elixir_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new elixir project with default templates. "));

    try tr.addSubcommand(elixir_cmd);

    // -----------------------------------------------------------------------
    // PARSING
    // -----------------------------------------------------------------------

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
            _ = handleZig();
        }
        return;
    }

    // nix command
    if (matches.subcommandMatches("nix")) |zig_cmd_matches| {
        if (zig_cmd_matches.containsArg("default")) {
            std.debug.print("Let's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            std.debug.print("\x1b[31mLet's create a new Nix project. <no args>\n", .{});
        }
        return;
    }
}

fn handleZig() bool {
    if (!checkFolderZig()) {
        log.err("\x1b[31mCould not create the templates folder\n", .{});
        return false;
    }

    _ = copyTemplatesZig();

    return true;
}

fn checkFolderZig() bool {
    const cwd = std.fs.cwd();
    if (cwd.access("templates/zig", .{ .mode = .read_write })) |_| {
        return true;
    } else |_| {
        log.info("Zig templates folder not found.\n", .{});
        cwd.makeDir("templates/zig") catch |creationError| {
            log.err("\x1b[31mError creating the zig templates folder. [{!}]\n", .{creationError});
            return false;
        };
        _ = cwd.openDir("templates/zig", .{}) catch |err| {
            log.err("\x1b[31mError accessing the newly created zig templates folder. [{!}]\n", .{err});
            return false;
        };
        return true;
    }
    return false;
}

fn copyTemplatesZig() bool {
    const cwd = std.fs.cwd();
    var pathBuffer: [1024]u8 = undefined;
    var templatesFolder: std.fs.Dir = undefined;
    const exeDirPath = std.fs.selfExeDirPath(&pathBuffer) catch |err| {
        log.err("\x1b[31mCould not retrieve path to the main program [{!}]\n", .{err});
        return false;
    };
    log.debug("Path to the main exe: {s}\n", .{exeDirPath});

    const exeDir = std.fs.openDirAbsolute(exeDirPath, .{ .access_sub_paths = true }) catch |err| {
        log.err("\x1b[31mCould not open the directory of the main program. [{!}]\n", .{err});
        return false;
    };

    const parentDirPath = getParentDirectory(exeDirPath);
    var parentDir = std.fs.openDirAbsolute(parentDirPath, .{ .access_sub_paths = true, .iterate = true }) catch |err| {
        log.err("\x1b[31mCould not open the parent directory of the main program. [{!}]\n", .{err});
        return false;
    };
    const walker = parentDir.walk(allocator) catch |err| {
        log.err("CopyTemplatesZig: Could not create the walker for the parent folder. [{!}]\n", .{err});
        return false;
    };
    var i: u8 = 0;
    while (true) : (i += 1) {
        const currentEntry = walker.next() catch return false;

        if (currentEntry) |current| {
            if (current.dir.openDir("templates", .{ .access_sub_paths = true, .iterate = true })) |foundTemplatesFolder| {
                templatesFolder = foundTemplatesFolder;
                break;
            } else |err| {
                switch (err) {
                    .BadPathName => {},
                }
            }
            std.debug.print("Walker: {d} - {any}\n", .{});
        }
    }
    std.debug.print("What's a walker? {any}\n", .{walker});
    _ = cwd;
    _ = exeDir;
    return true;
}

fn getParentDirectory(dir: anytype) []const u8 {
    switch (@TypeOf(dir)) {
        std.fs.Dir => {
            @compileError("GetParentDirectory is currently unimplemented for Dirs");
            //std.debug.print("GetParentDirectory found a Dir!\n", .{});
            //const meta = std.fs.Dir.metadata() catch |err| {
            //log.err("GetParentDirectory: Could not retrieve metadata for the passed folder. [{!}]\n", .{err});
            //return "";
            //};
            // TODO: Find a way to get the path
            //_ = meta;
            //return "";
        },
        []const u8 => {
            if (std.fs.path.dirname(dir)) |parent| {
                std.debug.print("Parent directory: '{s}'\n", .{parent});
                log.info("GetParentDirectory: Parent directory of {s} is {s}\n", .{ dir, parent });
                return parent;
            } else {
                std.debug.print("No parent directory (root or empty)\n", .{});
                return "";
            }
        },
        else => @compileError("Expected std.fs.Dir or []const u8, found " ++ @typeName(@TypeOf(dir))),
    }
}
