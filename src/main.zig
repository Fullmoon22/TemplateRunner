const std = @import("std");
const yazap = @import("yazap");
const log = std.log;

const allocator = std.heap.page_allocator;

const DirOrPath = union(enum) {
    dir: std.fs.Dir,
    path: []u8,
};

const CopyResult = struct { success: u8, failure: u8, ignored: u8 };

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
    const cwd = std.fs.cwd();
    if (!checkFolderZig(cwd)) {
        log.err("\x1b[31mCould not create the templates folder\n", .{});
        return false;
    }

    _ = copyTemplatesZig(cwd);

    return true;
}

fn checkFolderZig(cwd: std.fs.Dir) bool {
    //const cwd = std.fs.cwd();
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

fn copyTemplatesZig(cwdtmp: std.fs.Dir) bool {
    //const cwd = std.fs.cwd();
    //const cwd = std.fs.openDirAbsolute(getDirectoryPath(std.fs.cwd()) orelse return false, .{ .access_sub_paths = true, .iterate = true }) catch return false;
    //var cwdtmp = std.fs.cwd();
    const cwd = cwdtmp.openDir(".", .{ .access_sub_paths = true, .iterate = true }) catch return false;
    const cwdPathTMP = getDirectoryPath(cwd) orelse {
        log.err("CopyTemplatesZig: cwdPath returned null.\n", .{});
        return false;
    };
    log.debug("copyTemplatesZig: Returned cwd path: [{s}]\n", .{cwdPathTMP});
    //const cwdPath = allocator.dupe(u8, cwdPathTMP) catch return false;
    const cwdPath = cwdPathTMP;
    log.debug("CopyTemplatesZig: returned cwd path after duping: [{s}]\n", .{cwdPath});
    const lang: []const u8 = "zig";
    const templatesDirPathTMP = searchTemplatesFolder(lang) orelse {
        log.err("CopyTemplatesZig: templatesDir returned null.\n", .{});
        return false;
    };
    const templatesDirPath: []const u8 = allocator.dupe(u8, templatesDirPathTMP) catch return false;
    log.debug("CopyTemplatesZig: Retrieved path to the templates dir: [{s}]\n", .{templatesDirPath});
    log.debug("copyTemplatesZig: I could find the templates dir.\n", .{});
    cwd.makePath("templates/zig") catch |err| {
        log.err("CopyTemplatesZig: Couldn't create the templates/zig folder [{!}]\n", .{err});
        return false;
    };
    log.debug("copyTemplatesZig: Found the templates folder.\n", .{});
    const stats = copyFiles(templatesDirPath, "zig") catch |err| {
        log.err("CopyTemplatesZig: There has been an error while trying to copy files over: [{!}]", .{err});
        return false;
    };

    std.debug.print("CopyTemplatesZig: There have been {d} successful copies and {d} failed ones.\n{d} files ignored.\n", .{ stats.success, stats.failure, stats.ignored });

    return true;
}

fn searchTemplatesFolder(language: []const u8) ?[]const u8 {
    var pathBuffer: [1024]u8 = undefined;
    const exeDirPath = std.fs.selfExeDirPath(&pathBuffer) catch |err| {
        log.err("\x1b[31mCould not retrieve path to the main program [{!}]\n", .{err});
        return null;
    };
    log.debug("Path to the main exe: {s}\n", .{exeDirPath});

    var exeDir = std.fs.openDirAbsolute(exeDirPath, .{ .access_sub_paths = true, .iterate = true }) catch |err| {
        log.err("\x1b[31mCould not open the directory of the main program. [{!}]\n", .{err});
        return null;
    };
    defer exeDir.close();

    // Search for templates folder by walking through parent directories
    var dirToCheck = exeDir;
    var attempts: u8 = 0;
    const maxAttempts = 10; // Prevent infinite loop

    while (attempts < maxAttempts) : (attempts += 1) {

        // TODO: Refactor this to work with dir paths instead of std.fs.Dir directly.

        // Check if "templates" exists in current directory
        if (dirToCheck.openDir("templates", .{ .access_sub_paths = true, .iterate = true })) |templatesDir| {
            //defer dirToCheck.close();
            const templatesPath = getDirectoryPath(templatesDir) orelse return null;
            log.debug("Found templates folder! [{s}]\n", .{templatesPath});
            var languageFolder = templatesDir.openDir(language, .{ .access_sub_paths = true, .iterate = true }) catch |err| {
                log.err("LanguageFolder: There was an error opening the language/{s} folder. [{!}]\n", .{ language, err });
                return null;
            };
            defer languageFolder.close();
            log.debug("Opened the templates {s} folder\n", .{language});
            const languageFolderPath = getDirectoryPath(languageFolder) orelse return null;
            log.debug("SearchTemplatesFolder: Language Folder Path: [{s}]\n", .{languageFolderPath});
            return languageFolderPath;
        } else |_| {
            // Templates folder not found, move to parent directory
            if (dirToCheck.openDir("..", .{ .access_sub_paths = true, .iterate = true })) |parentDir| {
                dirToCheck.close();
                dirToCheck = parentDir;
            } else |err| {
                log.err("Could not open parent directory: {!}\n", .{err});
                dirToCheck.close();
                return null;
            }
        }
    }
    return null;
}

fn copyFiles(templatesDirPath: []const u8, language: []const u8) !CopyResult {
    //const openFolder = templatesDir.op

    const cwd = std.fs.cwd();
    const cwdPath = getDirectoryPath(cwd) orelse return error.cwdtmpPath;

    log.debug("CopyFiles: I got to the start of copyfiles\n", .{});

    log.debug("Paths:\nTemplatesDirPath: [{s}]\ncwd: [{s}]\n", .{ templatesDirPath, cwdPath });

    var templatesDir = try std.fs.openDirAbsolute(templatesDirPath, .{ .access_sub_paths = true, .iterate = true });
    log.debug("I could get templatesDir\n", .{});
    const absPath = std.fs.path.isAbsolute(cwdPath);
    log.debug("copyFiles: {s} {s} absolute\n", .{ cwdPath, if (absPath) "is" else "is not" });
    const opencwd = try std.fs.openDirAbsolute(cwdPath, .{ .iterate = true });
    //defer {
    //templatesDir.close();
    //cwd.close();
    //}
    log.debug("CopyFiles: Templates dir: [{any}]\n", .{templatesDir});
    log.debug("CopyFiles: cwd dir: [{any}]\n", .{opencwd});
    var walker = try templatesDir.walk(allocator);

    log.debug("CopyFiles: Created the walker\n", .{});

    var success: u8 = 0;
    var failure: u8 = 0;
    var ignored: u8 = 0;

    while (try walker.next()) |entry| {
        log.debug("Into the walker", .{});
        switch (@TypeOf(entry)) {
            std.fs.File => {
                log.debug("copyFiles: Found a file! [{s}]", .{entry.basename});
                const currentFile = try std.fs.path.join(allocator, .{ templatesDir, entry.basename }) catch |err| {
                    failure += 1;
                    return err;
                };
                const copyPath = std.fs.path.join(allocator, .{ cwd, "templates", language, entry.basename }) catch |err| {
                    failure += 1;
                    return err;
                };
                std.fs.copyFileAbsolute(currentFile, copyPath, .{}) catch |err| {
                    failure += 1;
                    return err;
                };
                success += 1;
            },
            std.fs.Dir => {
                @compileError("CopyFiles is currently unimplemented for Dirs");
                //var walker2 = try entry.walk(allocator);
                //defer walker2.deinit();
                //while (try walker2.next()) |subentry| {

                //}
            },
            else => {
                log.warn("CopyFiles: Unsupported file type. [{s}]\nIgnoring.\n", .{entry.basename});
                ignored += 1;
            },
        }
    }
    //const Result = struct { success: u8, failure: u8, ignored: u8 };
    //const result = Result{ .success = success, .failure = failure, .ignored = ignored };
    //return result;
    log.debug("Returning results of CopyFiles\n", .{});
    const result = CopyResult{ .success = success, .failure = failure, .ignored = ignored };
    return result;
}

// ------------------------------------------------------------------------------------------
// HELPERS
// ------------------------------------------------------------------------------------------

//fn getDirectoryPath(dir: std.fs.Dir) ?[]const u8 {
//var buffer: [1024]u8 = undefined;
//log.debug("GetDirectoryPath: Dir arrived: [{any}]\n", .{dir});
//const returnPath = dir.realpath(".", &buffer) catch |err| {
//log.debug("GetDirectoryPath: \x1b[31mThere was an error retrieving the path of a folder. [{!}]\n", .{err});
//return null;
//};
//log.debug("getDirectoryPath: Returned path: [{s}]\n", .{returnPath});
//return returnPath;
//}

fn getDirectoryPath(dir: std.fs.Dir) ?[]const u8 {
    var buffer: [1024]u8 = undefined;
    const path = dir.realpath(".", &buffer) catch |err| {
        log.debug("GetDirectoryPath: \x1b[31mThere was an error retrieving the path of a folder. [{!}]\n", .{err});
        return null;
    };
    const returnPath: []const u8 = allocator.dupe(u8, path) catch return null;
    return returnPath;
}

// TODO: Remove this function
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
