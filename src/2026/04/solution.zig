const std = @import("std");
const input = @import("../../file.zig");


pub fn execute(io: std.Io, allocator: std.mem.Allocator) !void {
    const data = try input.read(io, allocator, "src/2026/04/input.txt");
    defer allocator.free(data);

    var lines = std.mem.tokenizeScalar(u8, data, '\n');

    var part1: usize = 0;
    while (lines.next()) |barcode| {
        part1 += minPattern(barcode);
    }
    std.log.debug("Part 1: {d}", .{part1});

    const big_barcode = try std.mem.replaceOwned(u8, allocator, data, "\n", "");
    defer allocator.free(big_barcode);

    std.log.debug("Part 2: {d}", .{minPattern(big_barcode)});
}

fn hasPatternLength(barcode: []const u8, pattern_length: usize) bool {
    for (0..pattern_length) |i_pattern| {
        var target_color: u8 = '?';
        var i_barcode = i_pattern;
        while(i_barcode < barcode.len) : (i_barcode += pattern_length) {
            const color = barcode[i_barcode];
            const matches = color == target_color or color == '?' or target_color == '?';
            if (color != '?') target_color = color;

            if (!matches) return false;
        }
    }
    return true;
}

fn minPattern(barcode: []const u8) usize {
    for (1..barcode.len) |size| {
        if (hasPatternLength(barcode, size)) return size;
    }

    return barcode.len;
}

const testing = std.testing;

test "hasPatternLength" {
    try testing.expectEqual(true, hasPatternLength("rgbr?br", 3));
}

test "minPattern" {
    try testing.expectEqual(3, minPattern("rgbrgb"));
}


// r g b r g b r
