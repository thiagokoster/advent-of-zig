const std = @import("std");
const input = @import("../../file.zig");

pub fn execute(io: std.Io, allocator: std.mem.Allocator) !void {
    const data = try input.read(io, allocator, "src/2026/03/input.txt");
    defer allocator.free(data);

    const map = try parseMap(allocator, data);
    defer allocator.free(map);

    var squares = countGridSquares(map);
    std.log.debug("Part 1: Squares {d}", .{squares});

    squares = countNonGridSquares(map);
    std.log.debug("Part 2: Squares {d}", .{squares});
}

fn parseMap(allocator: std.mem.Allocator, data: []u8) ![][]const u8{
    var map = std.ArrayList([]const u8).empty;

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |line| {
        try map.append(allocator, line);
    }

    return try map.toOwnedSlice(allocator);
}

fn countGridSquares(map: [][]const u8) usize {
    var count: usize = 0;
    for(0..map.len) |y| {
        for (0..map.len) |x| {
            //Tree found
            if (map[y][x] == '#') {
                // Calculate square size
                var k = x + 1;
                while (k < map.len) : (k +=1) {
                    const size = k - x;
                    if (isGridSquare(x, y, size, map)) {
                        count += 1;
                    }
                }
            }
        }
    }

    return count;
}

fn countNonGridSquares(map: [][]const u8) usize {
    var count: usize = 0;
    for(0..map.len) |y| {
        for (0..map.len) |x| {
            if (isTree(x, y, map)) {
                // Start at the same y and to the right
                for (y..map.len) |y2| {
                    for (x + 1..map.len) |x2|{
                        if (isTree(x2, y2, map)) {
                            const dx: i32 = @intCast(x2 - x);
                            const dy: i32 = @intCast(y2 - y);

                            // rotate 90 degrees
                            const rotated_x = -dy;
                            const rotated_y = dx;

                            const x4: i32 = @as(i32, @intCast(x)) + rotated_x;
                            const y4: i32 = @as(i32, @intCast(y)) + rotated_y;
                            if (outOfBounds(x4, map.len) or outOfBounds(y4, map.len)) {
                                continue;
                            }

                            const x3 = x4 + dx;
                            const y3 = y4 + dy;
                            if (outOfBounds(x3, map.len) or outOfBounds(y3, map.len)) {
                                continue;
                            }


                            if (isTree(@intCast(x3), @intCast(y3), map) and isTree(@intCast(x4), @intCast(y4), map)) {
                                count += 1;
                            }

                        }

                    }
                }
            }
        }
    }

    return count;
}

fn isGridSquare(x: usize, y: usize, size: usize, map: [][]const u8) bool {
    return isTree(x, y, map) 
        and isTree(x + size, y, map)
        and isTree(x + size, y + size, map)
        and isTree(x, y + size, map);
}

fn isTree(x: usize, y: usize, map: [][]const u8) bool {
    // Map is a square
    if (y >= map.len or x >= map.len) {
        return false;
    }
    return map[y][x] == '#';
}

fn outOfBounds(n: i32, size: usize) bool {
    return n < 0 or n > size;
}


