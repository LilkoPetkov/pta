const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // 1. Setup the first process (Producer: 'ls -l')
    var child1 = std.process.Child.init(&[_][]const u8{ "ls", "-l" }, allocator);
    child1.stdout_behavior = .Pipe;
    try child1.spawn();

    // 2. Setup the second process (Consumer: 'grep .zig')
    var child2 = std.process.Child.init(&[_][]const u8{ "grep", ".zig" }, allocator);
    child2.stdin_behavior = .Pipe;
    try child2.spawn();

    // 3. Pipe data from child1's stdout to child2's stdin
    // We use a buffer to copy data between the two processes.
    var buffer: [4096]u8 = undefined;
    while (true) {
        const bytes_read = try child1.stdout.?.read(&buffer);
        if (bytes_read == 0) break;
        try child2.stdin.?.writeAll(buffer[0..bytes_read]);
    }

    // 4. Close stdin to child2 so it knows no more data is coming
    // and wait for processes to complete.
    child2.stdin.?.close();
    child2.stdin = null;

    const term1 = try child1.wait();
    const term2 = try child2.wait();

    std.debug.print("Producer exited: {any}\nConsumer exited: {any}\n", .{ term1, term2 });
}
