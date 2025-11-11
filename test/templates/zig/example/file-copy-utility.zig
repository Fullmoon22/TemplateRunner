const std = @import("std");
const printf = std.debug.print;

fn CopyFile(file1: []const u8, file2: []const u8) !void {
    try std.fs.copyFileAbsolute(file1, file2, .{});
    return;
}

fn CheckExistence(path: []const u8) !std.fs.File {
    const file = std.fs.openFileAbsolute(path, .{ .mode = .read_write }) catch |err| {
        // If the file doesn't exist, create it
        if (err == error.FileNotFound) {
            return std.fs.createFileAbsolute(path, .{ .read = true, .truncate = true, .exclusive = true });
        }
        // If it's a different error, propagate it

        return err;
    };
    defer file.close();
    return file;
}

pub fn main() !void {
    const args = try std.process.argsAlloc(std.heap.page_allocator);

    if (args.len > 1) {
        if (args.len == 3) {
            printf("You are trying to copy {s} to {s}\n", .{ args[1], args[2] });

            const slice1: []const u8 = args[1];
            const slice2: []const u8 = args[2];

            _ = try CheckExistence(slice1);
            _ = try CheckExistence(slice2);

            try CopyFile(slice1, slice2);
        } else {
            printf("Correct use: [file1] [file2]\n", .{});
            return;
        }
    }

    return;
}
