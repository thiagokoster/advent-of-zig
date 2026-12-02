const std = @import("std");
const input = @import("../../file.zig");

pub fn execute(io: std.Io, allocator: std.mem.Allocator) !void {
    const data = try input.read(io, allocator, "src/2026/01/input.txt");
    defer allocator.free(data);

    var id_map : std.array_hash_map.String(u32) = .empty;
    defer id_map.deinit(allocator);

    var lines = std.mem.tokenizeScalar(u8, data, '\n');
    while (lines.next()) |line| {
        const result = try id_map.getOrPut(allocator, line);
        if (result.found_existing) {
            result.value_ptr.* += 1;
        } else {
            result.value_ptr.* = 0;
        }
    }

    id_map.sort(ByValueDesc{.values = id_map.values()});

    
    var part1: u32 = 1;
    const ids = id_map.keys();
    for (ids[0..3]) |id| {
        part1 *= try std.fmt.parseUnsigned(u32, id, 10);
    }

    std.log.debug("Part 1 {d}", .{part1});

    var part2: u32 = 1;
    for (ids[ids.len - 3..]) |id| {
        part2 *= try std.fmt.parseUnsigned(u32, id, 10);
    }
    std.log.debug("Part 2 {d}", .{part2});
}

const ByValueDesc = struct {
    values: []const u32,
    pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
        return ctx.values[a] > ctx.values[b];
    }
};


