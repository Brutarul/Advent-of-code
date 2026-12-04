const std = @import("std");

fn minimumInstructions(barcode: []const u8) usize {
    for (1..barcode.len + 1) |period| {
        var valid = true;

        for (period..barcode.len) |index| {
            const current = barcode[index];
            const previous = barcode[index - period];

            if (current != '?' and previous != '?' and current != previous) {
                valid = false;
                break;
            }
        }

        if (valid) return period;
    }

    return 1;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const cwd = std.Io.Dir.cwd();

    const input = try cwd.readFileAlloc(
        init.io,
        "src/2026/day04/input.txt",
        allocator,
        .limited(1024 * 1024),
    );
    defer allocator.free(input);

    var barcodes: std.ArrayList([]const u8) = .empty;
    defer barcodes.deinit(allocator);

    var combined: std.ArrayList(u8) = .empty;
    defer combined.deinit(allocator);

    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    while (lines.next()) |raw_line| {
        const line = std.mem.trim(u8, raw_line, "\r\t");
        if (line.len == 0) continue;

        try barcodes.append(allocator, line);
        try combined.appendSlice(allocator, line);
    }

    var part_one: usize = 0;

    for (barcodes.items) |barcode| {
        part_one += minimumInstructions(barcode);
    }

    const part_two = minimumInstructions(combined.items);

    std.debug.print("Part One: {d}\n", .{part_one});
    std.debug.print("Part Two: {d}\n", .{part_two});
}
