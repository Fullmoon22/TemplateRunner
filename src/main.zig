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
    if (!checkFolderZig()) {
        log.err("\x1b[31mCould not create the templates folder\n", .{});
        return false;
    }

    _ = copyTemplatesZig();

    return true;
}

fn checkFolderZig() bool {
    // TODO: Convert to generic
    const cwd = std.fs.cwd();
    if (cwd.access("templates/zig", .{ .mode = .read_write })) |_| {
        return true;
    } else |_| {
        log.info("Zig templates folder not found.\n", .{});
        cwd.makePath("templates/zig") catch |creationError| {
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
    // TODO: Convert to generic
    //const cwd = cwdtmp.openDir(".", .{ .access_sub_paths = true, .iterate = true }) catch return false;
    const cwd = std.fs.cwd();

    const lang: []const u8 = "zig";
    const templatesDirPathTMP = searchTemplatesFolder(lang) orelse {
        log.err("CopyTemplatesZig: templatesDir returned null.\n", .{});
        return false;
    };
    const templatesDirPath: []const u8 = allocator.dupe(u8, templatesDirPathTMP) catch return false;
    cwd.makePath("templates/zig") catch |err| {
        log.err("CopyTemplatesZig: Couldn't create the templates/zig folder [{!}]\n", .{err});
        return false;
    };
    const stats = copyFiles(templatesDirPath, "zig") catch |err| {
        log.err("CopyTemplatesZig: There has been an error while trying to copy files over: [{!}]", .{err});
        return false;
    };

    std.debug.print("There have been {d} successful copies and {d} failed ones.\n{d} files ignored.\n", .{ stats.success, stats.failure, stats.ignored });

    return true;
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
        var buffer: [1024]u8 = undefined;
        const dirToCheckPath = dirToCheck.realpath(".", &buffer) catch return null;
        log.debug("SearchTemplatesFolder: Searching through {s} [Attempt: {d}]\n", .{ dirToCheckPath, attempts });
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

fn copyFiles2(templatesDirPath: []const u8, language: []const u8) !CopyResult {
    //const openFolder = templatesDir.op

    var buffer: [1024]u8 = undefined;
    const cwd = std.fs.cwd();
    const cwdPath = try cwd.realpath(".", &buffer);
    var templatesDir = try std.fs.openDirAbsolute(templatesDirPath, .{ .access_sub_paths = true, .iterate = true });
    var walker = try templatesDir.walk(allocator);

    var success: u8 = 0;
    var failure: u8 = 0;
    var ignored: u8 = 0;

    // copyFolderFiles(sourcePath: []const u8, destPath: []const u8)
    // sourcePath must be the path to the templates/language close to the executable (in the nix-store)
    // destPath must be the templates/language directory of the cwd

    while (try walker.next()) |entry| {
        log.debug("Into the walker", .{});
        switch (entry.kind) {
            std.fs.File.Kind.file => {
                log.debug("copyFiles: Found a file! [{s}]", .{entry.basename});
                const currentFile = std.fs.path.join(allocator, &.{ templatesDirPath, entry.basename }) catch |err| {
                    failure += 1;
                    return err;
                };
                const copyPath = std.fs.path.join(allocator, &.{ cwdPath, "templates", language, entry.basename }) catch |err| {
                    failure += 1;
                    return err;
                };
                log.debug("CopyFiles: currentFile: [{s}]\nCopyPath = [{s}]\n", .{ currentFile, copyPath });
                std.fs.copyFileAbsolute(currentFile, copyPath, .{}) catch |err| {
                    failure += 1;
                    return err;
                };
                _ = std.fs.openFileAbsolute(copyPath, .{ .mode = .read_write }) catch |err| {
                    log.err("Could not open the 'copied' file at [{s}]\n[{!}]\n", .{ copyPath, err });
                    failure += 1;
                    return err;
                };
                success += 1;
            },
            std.fs.File.Kind.directory => {
                // TODO: Implement. Probably gonna have to be recursive, so I guess it needs serious and good refactoring.
                //@compileError("CopyFiles is currently unimplemented for Dirs");
                log.err("CopyFiles is currently not implemented for directories.\n", .{});
                continue;
            },
            else => {
                log.warn("CopyFiles: Unsupported file type. [{s}] [Type: {any}] [Kind: {any}]\nIgnoring.\n", .{ entry.basename, @TypeOf(entry), entry.kind });
                ignored += 1;
            },
        }
    }
    const result = CopyResult{ .success = success, .failure = failure, .ignored = ignored };
    return result;
}

fn copyFiles(templatesDirPath: []const u8, language: []const u8) !CopyResult {
    var buffer: [1024]u8 = undefined;
    const cwd = std.fs.cwd();
    const cwdPath = try cwd.realpath(".", &buffer);

    const success: u8 = 0;
    const failure: u8 = 0;
    const ignored: u8 = 0;

    // copyFolderFiles(sourcePath: []const u8, destPath: []const u8)
    // sourcePath must be the path to the templates/language close to the executable (in the nix-store)
    // destPath must be the templates/language directory of the cwd

    const sourcePath = templatesDirPath;
    const destPath = try std.fs.path.join(allocator, &.{ cwdPath, "templates", language });

    copyFolderFiles(sourcePath, destPath) catch |err| {
        log.err("CopyFiles: There was an error from copyFolderFiles: [{!}]\n", .{err});
        return err;
    };

    const result = CopyResult{ .success = success, .failure = failure, .ignored = ignored };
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

fn copyFolderFiles(sourcePath: []const u8, destPath: []const u8) !void {
    // SourcePath is the path to the templates/language-of-choice in the nix-store close to the executable.
    // destPath is the templates/language-of-choice after the cwd.
    var sourceDir = try std.fs.openDirAbsolute(sourcePath, .{ .access_sub_paths = true, .iterate = true });
    //const destDir = try std.fs.openDirAbsolute(destPath, .{ .access_sub_paths = true, .iterate = true });
    var walker = try sourceDir.walk(allocator);

    while (try walker.next()) |entry| {
        log.debug("Into the walker", .{});
        switch (entry.kind) {
            std.fs.File.Kind.file => {
                log.debug("copyFiles: Found a file! [{s}]", .{entry.basename});
                const currentFile = std.fs.path.join(allocator, &.{ sourcePath, entry.basename }) catch |err| {
                    return err;
                };
                const copyPath = std.fs.path.join(allocator, &.{ destPath, entry.basename }) catch |err| {
                    return err;
                };
                log.debug("CopyFiles: currentFile: [{s}]\nCopyPath = [{s}]\n", .{ currentFile, copyPath });
                std.fs.copyFileAbsolute(currentFile, copyPath, .{}) catch |err| {
                    return err;
                };
                _ = std.fs.openFileAbsolute(copyPath, .{ .mode = .read_write }) catch |err| {
                    log.err("Could not open the 'copied' file at [{s}]\n[{!}]\n", .{ copyPath, err });
                    return err;
                };
            },
            std.fs.File.Kind.directory => {
                // TODO: Implement. Probably gonna have to be recursive, so I guess it needs serious and good refactoring.
                //@compileError("CopyFiles is currently unimplemented for Dirs");
                log.err("CopyFiles is currently not implemented for directories.\n", .{});
                continue;
            },
            else => {
                log.warn("CopyFiles: Unsupported file type. [{s}] [Type: {any}] [Kind: {any}]\nIgnoring.\n", .{ entry.basename, @TypeOf(entry), entry.kind });
            },
        }
    }
}
