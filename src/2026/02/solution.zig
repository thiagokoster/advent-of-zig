const std = @import("std");
const input = @import("../../file.zig");

const colors: [6]u8 = [_]u8{'r', 'o', 'y', 'g', 'b', 'v'};

pub fn execute(io: std.Io, allocator: std.mem.Allocator) !void {
    const data = try input.read(io, allocator, "src/2026/02/input.txt");
    defer allocator.free(data);

    var distance : i32= 0;
    var position : u8 = 'r';
    var i :usize = 0;
    while (i < data.len - 1) : (i += 1) {
        distance += travel(position, data[i]);
        position = data[i];
    }
    std.log.debug("Part 1 {d}", .{distance});

    
    var map = try mapInstructions(allocator, data);
    defer map.deinit(allocator);

    position= 'r';
    distance = 0;
    while(map.count() > 0) {
        const target = getLongest(position, &map) orelse break;
        distance += travel(position, target);
        position = target;
    }

    std.log.debug("Part 2 {d}", .{distance});
}

fn mapInstructions(allocator: std.mem.Allocator, instructions: []u8) !std.array_hash_map.Auto(u8, usize) {
    var map = std.array_hash_map.Auto(u8, usize).empty;

    for (instructions) |instruction| {
        const entry = try map.getOrPut(allocator, instruction);
        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    return map;
}

fn getLongest(current: u8, instructions: *std.array_hash_map.Auto(u8, usize)) ?u8 {
    var target = current;
    var attempts : usize = 0;
    var i: i32 = @intCast(colorToPos(current));
    while (attempts <= 6) {
        const entry = instructions.getEntry(target);
        if (entry) |e| {
            const longest = e.key_ptr.*;
            e.value_ptr.* -= 1;
            if (e.value_ptr.* == 0) {
                _ = instructions.swapRemove(entry.?.key_ptr.*);
            }
            return longest;
        }  

        i = @mod((i - 1 ), 6);
        target = colors[@intCast(i)];
        attempts += 1;
    }

    return null;
}


fn travel(current: u8, target: u8) i32 {
    const distance = @as(i32, @intCast(colorToPos(target))) - @as(i32, @intCast(colorToPos(current)));
    if (distance == 0) {
        return 6;
    }
    return @mod(distance, 6);
}

fn colorToPos(color: u8) usize {
    return switch (color) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable
    };
}

const testing = std.testing;

test "travel" {
    try testing.expectEqual(travel('r', 'o'), 1);
    try testing.expectEqual(travel('o', 'b'), 3);
    try testing.expectEqual(travel('b', 'b'), 6);
    try testing.expectEqual(travel('b', 'v'), 1);
    try testing.expectEqual(travel('v', 'b'), 5);
}

test "getLongest" {
    std.testing.log_level = .debug;
    var instructions: std.array_hash_map.Auto(u8, usize) = .empty;
    defer instructions.deinit(testing.allocator);
    try instructions.put(testing.allocator, 'r', 1);
    try instructions.put(testing.allocator, 'o', 1);

    try testing.expectEqual('r', getLongest('r', &instructions));
    try testing.expectEqual('o', getLongest('r', &instructions));

    try testing.expectEqual(0, instructions.count());
}
