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
    //log.defaultLog(std.log.Level.info, .default, "", .{});

    var app = yazap.App.init(allocator, "tr", "My custom Zig Template Runner");
    defer app.deinit();

    // Adding commands
    var tr = app.rootCommand();

    // preserved as example.
    //try tr.addArg(yazap.Arg.positional("LANGUAGE", "Language: Specify the language you want the templates for.", 1));
    //try tr.addArg(
    //yazap.Arg.booleanOption("version", 'v', "Check the version of Template Runner."),
    //);

    // -----------------------------------------------------------------------
    // COMMANDS
    // -----------------------------------------------------------------------

    // zig command
    const zig_cmd = app.createCommand("zig", "Create a new Zig project.");

    // preserved as example.
    //try zig_cmd.addArg(yazap.Arg.booleanOption("default", 'd', "Create a new Zig project with default templates."));

    try tr.addSubcommand(zig_cmd);

    // nix command
    const nix_cmd = app.createCommand("nix", "Create a new Nix project.");

    try tr.addSubcommand(nix_cmd);

    // python command
    const python_cmd = app.createCommand("python", "Create a new Python project.");

    try tr.addSubcommand(python_cmd);

    // svelte command
    const svelte_cmd = app.createCommand("svelte", "Create a new svelte project.");

    try tr.addSubcommand(svelte_cmd);

    // bash command
    const bash_cmd = app.createCommand("bash", "Create a new bash project.");

    try tr.addSubcommand(bash_cmd);

    // lua command
    const lua_cmd = app.createCommand("lua", "Create a new lua project.");

    try tr.addSubcommand(lua_cmd);

    // elixir command
    const elixir_cmd = app.createCommand("elixir", "Create a new elixir project.");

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
            //std.debug.print("Let's create a new Zig project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("Let's create a new Zig project. <no args>\n", .{});
            //handleZig();
            handleCMD("zig");
        }
        return;
    }

    // nix command
    if (matches.subcommandMatches("nix")) |nix_cmd_matches| {
        if (nix_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("nix");
        }
        return;
    }

    // python command
    if (matches.subcommandMatches("python")) |python_cmd_matches| {
        if (python_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("python");
        }
        return;
    }

    // svelte command
    if (matches.subcommandMatches("svelte")) |svelte_cmd_matches| {
        if (svelte_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("svelte");
        }
        return;
    }

    // bash command
    if (matches.subcommandMatches("bash")) |bash_cmd_matches| {
        if (bash_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("bash");
        }
        return;
    }

    // lua command
    if (matches.subcommandMatches("nix")) |lua_cmd_matches| {
        if (lua_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("lua");
        }
        return;
    }

    // elixir command
    if (matches.subcommandMatches("elixir")) |elixir_cmd_matches| {
        if (elixir_cmd_matches.containsArg("default")) {
            //std.debug.print("\x1b[37mLet's create a new Nix project with default templates. <default>\n", .{});
            return;
        } else {
            //std.debug.print("\x1b[37mLet's create a new Nix project. <no args>\n", .{});
            handleCMD("elixir");
        }
        return;
    }
}

fn handleCMD(lang: []const u8) void {
    std.debug.print("\x1b[37mGathering {s} templates.\n", .{lang});
    checkFolders(lang);

    const templatesStats = copyTemplates(lang);

    const shellsStats = copyShells();

    printStats(templatesStats, shellsStats);
}

fn checkFolder(language: []const u8) bool {
    const cwd = std.fs.cwd();
    const subpath = std.mem.concat(allocator, u8, &[_][]const u8{ "templates/", language }) catch return false;
    if (cwd.access(subpath, .{ .mode = .read_write })) |_| {
        return true;
    } else |_| {
        log.info("{s} templates folder not found.\n", .{language});
        cwd.makePath(subpath) catch |creationError| {
            log.err("\x1b[31mError creating the {s} templates folder. [{!}]\n", .{ language, creationError });
            return false;
        };
        _ = cwd.openDir(subpath, .{}) catch |err| {
            log.err("\x1b[31mError accessing the newly created {s} templates folder. [{!}]\n", .{ language, err });
            return false;
        };
        return true;
    }
    return false;
}

fn copyTemplates(lang: []const u8) ?CopyResult {
    const cwd = std.fs.cwd();

    const templatesDirPathTMP = searchTemplatesFolder(lang) orelse {
        log.err("CopyTemplates: templatesDir returned null.\n", .{});
        return null;
    };
    const subpath: []const u8 = std.mem.concat(allocator, u8, &.{ "templates/", lang }) catch return null;
    const templatesDirPath: []const u8 = allocator.dupe(u8, templatesDirPathTMP) catch return null;
    cwd.makePath(subpath) catch |err| {
        log.err("CopyTemplates: Couldn't create the templates/{s} folder [{!}]\n", .{ lang, err });
        return null;
    };
    const stats = copyFiles(templatesDirPath, lang) catch |err| {
        log.err("CopyTemplates: There has been an error while trying to copy files over: [{!}]", .{err});
        return null;
    };

    return stats;
}

fn copyShells() ?CopyResult {
    const cwd = std.fs.cwd();

    const templatesDirPathTMP = searchTemplatesFolder("shells") orelse {
        log.err("CopyTemplates: templatesDir returned null.\n", .{});
        return null;
    };
    const subpath: []const u8 = std.mem.concat(allocator, u8, &.{ "templates/", "shells" }) catch return null;
    const templatesDirPath: []const u8 = allocator.dupe(u8, templatesDirPathTMP) catch return null;
    cwd.makePath(subpath) catch |err| {
        log.err("CopyTemplates: Couldn't create the templates/{s} folder [{!}]\n", .{ "shells", err });
        return null;
    };
    const stats = copyFiles(templatesDirPath, "shells") catch |err| {
        log.err("CopyTemplates: There has been an error while trying to copy files over: [{!}]", .{err});
        return null;
    };

    return stats;
}

fn searchTemplatesFolder(language: []const u8) ?[]const u8 {
    var pathBuffer: [1024]u8 = undefined;
    const exeDirPath = std.fs.selfExeDirPath(&pathBuffer) catch |err| {
        log.err("\x1b[31mCould not retrieve path to the main program [{!}]\n", .{err});
        return null;
    };
    //log.debug("Path to the main exe: {s}\n", .{exeDirPath});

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
        // Check if "templates" exists in current directory
        //var buffer: [1024]u8 = undefined;
        //const dirToCheckPath = dirToCheck.realpath(".", &buffer) catch return null;
        //log.debug("SearchTemplatesFolder: Searching through {s} [Attempt: {d}]\n", .{ dirToCheckPath, attempts });
        if (dirToCheck.openDir("templates", .{ .access_sub_paths = true, .iterate = true })) |templatesDir| {
            //defer dirToCheck.close();
            //const templatesPath = getDirectoryPath(templatesDir) orelse return null;
            //log.debug("Found templates folder! [{s}]\n", .{templatesPath});
            var languageFolder = templatesDir.openDir(language, .{ .access_sub_paths = true, .iterate = true }) catch |err| {
                log.err("LanguageFolder: There was an error opening the language/{s} folder. [{!}]\n", .{ language, err });
                return null;
            };
            defer languageFolder.close();
            //log.debug("Opened the templates {s} folder\n", .{language});
            const languageFolderPath = getDirectoryPath(languageFolder) orelse return null;
            //log.debug("SearchTemplatesFolder: Language Folder Path: [{s}]\n", .{languageFolderPath});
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
    var buffer: [1024]u8 = undefined;
    const cwd = std.fs.cwd();
    const cwdPath = try cwd.realpath(".", &buffer);

    // copyFolderFiles(sourcePath: []const u8, destPath: []const u8)
    // sourcePath must be the path to the templates/language close to the executable (in the nix-store)
    // destPath must be the templates/language directory of the cwd

    const sourcePath = templatesDirPath;
    const destPath = try std.fs.path.join(allocator, &.{ cwdPath, "templates", language });

    const result = copyFolderFiles(sourcePath, destPath) catch |err| {
        log.err("CopyFiles: There was an error from copyFolderFiles: [{!}]\n", .{err});
        return err;
    };

    return result;
}

// ------------------------------------------------------------------------------------------
// HELPERS
// ------------------------------------------------------------------------------------------

fn getDirectoryPath(dir: std.fs.Dir) ?[]const u8 {
    var buffer: [1024]u8 = undefined;
    const path = dir.realpath(".", &buffer) catch |err| {
        log.debug("GetDirectoryPath: \x1b[31mThere was an error retrieving the path of a folder. [{!}]\n", .{err});
        return null;
    };
    const returnPath: []const u8 = allocator.dupe(u8, path) catch return null;
    return returnPath;
}

fn copyFolderFiles(sourcePath: []const u8, destPath: []const u8) !CopyResult {

    // Preparing variables to hold the results
    var success: u8 = 0;
    var failure: u8 = 0;
    var ignored: u8 = 0;

    // SourcePath is the path to the templates/language-of-choice in the nix-store close to the executable.
    // destPath is the templates/language-of-choice after the cwd.
    var sourceDir = try std.fs.openDirAbsolute(sourcePath, .{ .access_sub_paths = true, .iterate = true });
    var walker = try sourceDir.walk(allocator);

    while (try walker.next()) |entry| {

        // Get the paths to the file and where to copy it.
        const fullSourcePath = try std.fs.path.join(allocator, &.{ sourcePath, entry.path });
        const fullDestPath = try std.fs.path.join(allocator, &.{ destPath, entry.path });
        switch (entry.kind) {
            std.fs.File.Kind.file => {
                std.fs.copyFileAbsolute(fullSourcePath, fullDestPath, .{}) catch |err| {
                    failure += 1;
                    return err;
                };
                _ = std.fs.openFileAbsolute(fullDestPath, .{ .mode = .read_write }) catch |err| {
                    log.err("Could not open the 'copied' file at [{s}]\n[{!}]\n", .{ fullDestPath, err });
                    failure += 1;
                    return err;
                };
                success += 1;
                continue;
            },
            std.fs.File.Kind.directory => {
                // No need to handle recursion manually. The walker already traverses subdirectories recursively (depth-first)
                std.fs.makeDirAbsolute(fullDestPath) catch |err| switch (err) {
                    error.PathAlreadyExists => {}, // This is fine
                    else => return err,
                };
                continue;
            },
            else => {
                log.warn("CopyFiles: Unsupported file type. [{s}] [Kind: {any}]\nIgnoring.\n", .{ entry.basename, entry.kind });
                ignored += 1;
                continue;
            },
        }
    }

    return CopyResult{ .success = success, .failure = failure, .ignored = ignored };
}

fn printStats(templateStats: ?CopyResult, shellStats: ?CopyResult) void {
    if (templateStats) |stats| {
        std.debug.print("\x1b[37mSuccessfully copied {d} files. [{d} failed/{d} ignored]\n", .{ stats.success, stats.failure, stats.ignored });
    }
    if (shellStats) |stats| {
        std.debug.print("\x1b[37mSuccessfully copied {d} shells. [{d} failed/{d} ignored]\n", .{ stats.success, stats.failure, stats.ignored });
    }
}

fn checkFolders(lang: []const u8) void {
    if (!checkFolder(lang)) {
        log.err("\x1b[31mCould not create the templates/{s} folder\n", .{lang});
    }

    if (!checkFolder("shells")) {
        log.err("\x1b[31mCould not create the shells folder\n", .{});
    }
}
