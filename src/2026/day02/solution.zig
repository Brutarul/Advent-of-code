const std = @import("std");

const colors = "roygbv";

pub fn main(init: std.process.Init) !void {
    var buffer: [4096]u8 = undefined;

    const cwd = std.Io.Dir.cwd();
    const waypoints = try cwd.readFile(
        init.io,
        "src/2026/day02/input.txt",
        &buffer,
    );

    std.debug.print("Advent of Code 2026 - Day 2\n", .{});

    const result_part1 = part1(waypoints);
    const result_part2 = part2(waypoints);

    std.debug.print("Part 1: {d}\n", .{result_part1});
    std.debug.print("Part 2: {d}\n", .{result_part2});
}

// PART 1: Follow instructions in their original order
fn part1(waypoints: []const u8) u64 {
    var current_position: usize = 0;
    var total_distance: u64 = 0;

    for (waypoints) |waypoint| {
        const target = std.mem.indexOfScalar(
            u8,
            colors,
            waypoint,
        ) orelse continue;

        const distance = calculateDistance(current_position, target);

        total_distance += distance;
        current_position = target;
    }

    return total_distance;
}

// PART 2: Rearrange instructions to maximize distance
fn part2(waypoints: []const u8) u64 {
    var frequency: [6]u64 = @splat(0);

    // Count available instructions
    for (waypoints) |waypoint| {
        const index = std.mem.indexOfScalar(
            u8,
            colors,
            waypoint,
        ) orelse continue;

        frequency[index] += 1;
    }

    var current_position: usize = 0;
    var total_distance: u64 = 0;

    while (true) {
        var best_distance: usize = 0;
        var best_position: ?usize = null;

        for (frequency, 0..) |count, index| {
            if (count == 0) continue;

            const distance = calculateDistance(current_position, index);

            if (distance > best_distance) {
                best_distance = distance;
                best_position = index;
            }
        }

        const target = best_position orelse break;

        total_distance += best_distance;
        current_position = target;
        frequency[target] -= 1;
    }

    return total_distance;
}

fn calculateDistance(current: usize, target: usize) usize {
    if (target >= current) {
        const distance = target - current;
        return if (distance == 0) 6 else distance;
    }

    return 6 - current + target;
}
