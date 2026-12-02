const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buffer: [4096]u8 = undefined;

    const cwd = std.Io.Dir.cwd();

    const waypoints = try cwd.readFile(init.io, "src/2026/day02/input.txt", &buffer);

    const colors = "roygbv";
    var current_position: usize = 0;
    var distance: usize = 0;
    var total_distance: u64 = 0;

    for (waypoints) |waypoint| {
        const target_position = std.mem.indexOfScalar(u8, colors, waypoint) orelse continue;

        if (target_position >= current_position) {
            distance = target_position - current_position;
        } else {
            distance = 6 - current_position + target_position;
        }

        if (distance == 0) {
            distance = 6;
        }

        total_distance += distance;
        current_position = target_position;
    }

    std.debug.print("total_distance: {d}\n", .{total_distance});
}
