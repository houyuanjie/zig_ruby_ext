const std = @import("std");

fn fetchRbConfig(b: *std.Build, key: []const u8) []const u8 {
    const cmd = std.fmt.allocPrint(
        b.allocator,
        "ruby -r rbconfig -e \"puts RbConfig::CONFIG.fetch('{s}')\"",
        .{key},
    ) catch |err| {
        std.debug.panic("Failed to format command: {}\n", .{err});
    };
    defer b.allocator.free(cmd);

    const result = std.process.Child.run(.{
        .allocator = b.allocator,
        .argv = &[_][]const u8{ "sh", "-c", cmd },
    }) catch |err| {
        std.debug.panic("Failed to fetch {s}: {}\n", .{ key, err });
    };
    defer b.allocator.free(result.stdout);
    defer b.allocator.free(result.stderr);

    return b.dupe(std.mem.trim(u8, result.stdout, "\n"));
}

fn linkSystemRuby(b: *std.Build, mod: *std.Build.Module) void {
    const ruby_header_dir = fetchRbConfig(b, "rubyhdrdir");
    const ruby_arch_header_dir = fetchRbConfig(b, "rubyarchhdrdir");
    const ruby_lib_dir = fetchRbConfig(b, "libdir");

    mod.addIncludePath(.{ .cwd_relative = ruby_header_dir });
    mod.addIncludePath(.{ .cwd_relative = ruby_arch_header_dir });
    mod.addLibraryPath(.{ .cwd_relative = ruby_lib_dir });
    mod.linkSystemLibrary("ruby", .{});
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{ .preferred_optimize_mode = .ReleaseFast });

    const sum_lib = b.addLibrary(.{
        .name = "sum",
        .linkage = .dynamic,
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .root_source_file = b.path("src/sum.zig"),
        }),
    });
    linkSystemRuby(b, sum_lib.root_module);

    const install_sum_lib = b.addInstallFile(sum_lib.getEmittedBin(), "lib/sum.so");
    b.getInstallStep().dependOn(&install_sum_lib.step);
}
