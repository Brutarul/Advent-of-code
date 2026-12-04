const std = @import("std");

const Point = struct {
    r: i64,
    c: i64,
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const cwd = std.Io.Dir.cwd();

    const map = try cwd.readFileAlloc(
        init.io,
        "src/2026/day03/input.txt",
        allocator,
        .limited(1024 * 1024),
    );
    defer allocator.free(map);

    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(allocator);

    var iterator = std.mem.tokenizeScalar(u8, map, '\n');

    while (iterator.next()) |line| {
        const trimmed = std.mem.trim(u8, line, "\r\t ");
        if (trimmed.len == 0) continue;

        try rows.append(allocator, trimmed);
    }

    const part1 = countPart1(rows.items);
    const part2 = try countPart2(allocator, rows.items);

    std.debug.print("Part 1: {d}\n", .{part1});
    std.debug.print("Part 2: {d}\n", .{part2});
}

fn countPart1(rows: []const []const u8) u64 {
    var square_count: u64 = 0;

    for (rows, 0..) |top_row, r1| {
        for (rows[r1 + 1 ..], r1 + 1..) |bottom_row, r2| {
            for (0..top_row.len) |c1| {
                for (c1 + 1..top_row.len) |c2| {
                    if (r2 - r1 != c2 - c1) continue;

                    if (top_row[c1] == '#' and
                        top_row[c2] == '#' and
                        bottom_row[c1] == '#' and
                        bottom_row[c2] == '#')
                    {
                        square_count += 1;
                    }
                }
            }
        }
    }

    return square_count;
}

fn countPart2(
    allocator: std.mem.Allocator,
    rows: []const []const u8,
) !u64 {
    var trees: std.ArrayList(Point) = .empty;
    defer trees.deinit(allocator);

    for (rows, 0..) |row, r| {
        for (row, 0..) |cell, c| {
            if (cell == '#') {
                try trees.append(allocator, .{
                    .r = @intCast(r),
                    .c = @intCast(c),
                });
            }
        }
    }

    var square_count: u64 = 0;

    for (trees.items, 0..) |a, i| {
        for (trees.items[i + 1 ..]) |b| {
            const dr = b.r - a.r;
            const dc = b.c - a.c;

            const rotations = [_]Point{
                .{ .r = -dc, .c = dr },
                .{ .r = dc, .c = -dr },
            };

            for (rotations) |rotation| {
                const c = Point{
                    .r = a.r + rotation.r,
                    .c = a.c + rotation.c,
                };

                const d = Point{
                    .r = b.r + rotation.r,
                    .c = b.c + rotation.c,
                };

                if (isTree(rows, c) and isTree(rows, d)) {
                    square_count += 1;
                }
            }
        }
    }

    return square_count / 4;
}

fn isTree(rows: []const []const u8, point: Point) bool {
    if (point.r < 0 or point.c < 0) return false;

    const r: usize = @intCast(point.r);
    const c: usize = @intCast(point.c);

    if (r >= rows.len) return false;
    if (c >= rows[r].len) return false;

    return rows[r][c] == '#';
}
