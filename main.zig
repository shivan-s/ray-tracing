const std = @import("std");

const Io = std.Io;
const Dir = Io.Dir;
const math = std.math;
const print = std.debug.print;

pub fn main(_: std.process.Init) !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var threaded: Io.Threaded = .init(allocator, .{});
    defer threaded.deinit();
    const io = threaded.io();

    const file_name = "first.ppm";
    const file = try Dir.cwd().createFile(io, file_name, .{});
    defer file.close(io);

    var buf: [2048]u8 = undefined;
    var file_writer = file.writer(io, &buf);
    const writer: *Io.Writer = &file_writer.interface;

    const image_h = 255;
    const image_w = 255;

    try writer.print("P3\n {d} {d} \n255\n", .{ image_h, image_w });

    var h: u8 = 0;
    while (h < image_h) : (h += 1) {
        var w: u8 = 0;
        while (w < image_w) : (w += 1) {
            const _h: f32 = @floatFromInt(h);
            const _w: f32 = @floatFromInt(w);
            const _r: f32 = @divTrunc(_h * 255.999, image_h - 1);
            const _g: f32 = @divTrunc(_w * 255.999, image_w - 1);
            const _b: f32 = @divTrunc(_w * 255.999, image_w - 1);

            const r: u8 = @trunc(_r);
            const g: u8 = @trunc(_g);
            const b: u8 = @trunc(_b);
            try writer.print("{d} {d} {d}\n", .{ r, g, b });
        }
    }

    try writer.flush();
}
