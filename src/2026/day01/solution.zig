const std = @import("std");

pub fn main(init: std.process.Init) !void {
    // File Parsing
    const allocator = init.gpa;

    const cwd = std.Io.Dir.cwd();
    const input = try cwd.readFileAlloc(
        init.io,
        "src/2026/day01/input.txt",
        allocator,
        .limited(1024 * 1024),
    );

    defer allocator.free(input);

    var list_of_number: std.ArrayList(u32) = .empty;
    defer list_of_number.deinit(allocator);

    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    while (lines.next()) |raw_line| {
        const line = std.mem.trim(u8, raw_line, "\r\t");
        if (line.len == 0) continue;
        const number = try std.fmt.parseInt(u32, line, 10);
        try list_of_number.append(allocator, number);
    }

    std.debug.print("Advent of Code 2026 - Day 1\n", .{});
    std.debug.print("Numbers parsed: {d}\n", .{
        list_of_number.items.len,
    });

    // Solution to find the most common IDs and multiply them
    var map: std.AutoHashMap(u32, u32) = .init(allocator);
    defer map.deinit();

    const Entry = struct {
        number: u32 = 0,
        frequency: u32 = 0,
    };
    var highest = Entry{};
    var second = Entry{};
    var third = Entry{};

    for (list_of_number.items) |number| {
        if (map.getPtr(number)) |frequency| {
            frequency.* += 1;
        } else {
            try map.put(number, 1);
        }
    }

    var iterator = map.iterator();

    while (iterator.next()) |entry| {
        const number = entry.key_ptr.*;
        const frequency = entry.value_ptr.*;
        if (frequency > highest.frequency) {
            third = second;
            second = highest;
            highest = .{
                .number = number,
                .frequency = frequency,
            };
        } else if (frequency > second.frequency) {
            third = second;
            second = .{
                .number = number,
                .frequency = frequency,
            };
        } else if (frequency > third.frequency) {
            third = .{
                .number = number,
                .frequency = frequency,
            };
        }
    }

    std.debug.print("Highest number {d} frequency {d}\n", .{ highest.number, highest.frequency });
    std.debug.print("Second highest number {d} frequency {d}\n", .{ second.number, second.frequency });
    std.debug.print("Third highest number {d} frequency {d}\n", .{ third.number, third.frequency });
    //result
    std.debug.print("The result is {d}\n", .{highest.number * second.number * third.number});
}
