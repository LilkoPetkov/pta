const std = @import("std");
const pta = @import("sbat");
const mvzr = @import("mvzr");
const Allocator = std.mem.Allocator;

pub fn main() !void {
    const pattern: []const u8 = ".*\\.?(\\w+)";
    var file_pattern = mvzr.compile(pattern);
    if (file_pattern == null) {
        std.debug.print("could not compile pattern: {s}", .{pattern});
        return;
    }

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    if (!try batExists(allocator)) {
        std.debug.print("'bat' binary is not present on your system", .{});
        return;
    }

    var arr: std.ArrayList([]const u8) = try .initCapacity(allocator, 32);
    defer arr.deinit(allocator);

    var args = std.process.args();
    defer args.deinit();

    if (args.inner.count == 1) {
        return error.MissingArgument;
    }

    _ = args.inner.skip();

    var match: ?mvzr.Match = null;

    while (args.inner.next()) |arg| {
        match = mvzr.Regex.match(&file_pattern.?, arg);

        try arr.append(allocator, arg);
    }

    if (match != null) {
        try runBat(allocator, match.?.slice);
    } else {
        try runBatWithPipe(
            allocator,
            &arr,
        );
    }
}

fn runBat(allocator: Allocator, file_name: []const u8) !void {
    var bat: std.process.Child = .init(&.{
        "bat",
        file_name,
        "--paging",
        "always",
    }, allocator);

    bat.stdout_behavior = .Inherit;
    bat.stderr_behavior = .Inherit;

    try bat.spawn();

    _ = try bat.wait();
}

fn runBatWithPipe(allocator: Allocator, arr: *std.ArrayList([]const u8)) !void {
    var main_cmd: std.process.Child = .init(arr.items, allocator);
    main_cmd.stdout_behavior = .Pipe;
    try main_cmd.spawn();

    var bat_process: std.process.Child = .init(&.{
        "bat",
        "-l",
        "man",
        "--paging",
        "always",
    }, allocator);
    bat_process.stdin_behavior = .Pipe;
    try bat_process.spawn();

    var buf: [1024 * 16]u8 = undefined;

    while (true) {
        const bytes_read = try main_cmd.stdout.?.read(&buf);
        if (bytes_read == 0) break;
        try bat_process.stdin.?.writeAll(buf[0..bytes_read]);
    }

    bat_process.stdin.?.close();
    bat_process.stdin = null;

    _ = try main_cmd.wait();
    _ = try bat_process.wait();
}

fn batExists(allocator: Allocator) !bool {
    var child_process: std.process.Child = .init(&.{ "which", "bat" }, allocator);

    child_process.stdout_behavior = .Pipe;
    child_process.stderr_behavior = .Ignore;

    try child_process.spawn();

    const result = try child_process.wait();

    if (result.Exited == 0) {
        return true;
    }
    return false;
}
