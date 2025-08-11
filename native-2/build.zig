const std = @import("std");

fn rubyConfig(b: *std.Build, key: []const u8) []const u8 {
    const expr = b.fmt("print RbConfig::CONFIG[\"{s}\"]", .{key});
    const result = std.process.Child.run(.{
        .allocator = b.allocator,
        .argv = &.{ "ruby", "-rrbconfig", "-e", expr },
    }) catch @panic("failed to run ruby");
    return std.mem.trim(u8, result.stdout, " \r\n\t");
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const rubyhdrdir = rubyConfig(b, "rubyhdrdir");
    const rubyarchhdrdir = rubyConfig(b, "rubyarchhdrdir");

    const mod = b.createModule(.{
        .root_source_file = b.path("src/ext.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    mod.addIncludePath(.{ .cwd_relative = rubyhdrdir });
    if (rubyarchhdrdir.len != 0) mod.addIncludePath(.{ .cwd_relative = rubyarchhdrdir });

    const lib = b.addLibrary(.{
        .name = "myzig",
        .linkage = .dynamic,
        .root_module = mod,
    });

    lib.linker_allow_shlib_undefined = true;

    const dlextext = switch (target.result.os.tag) {
        .macos => "bundle",
        .windows => "dll",
        else => "so",
    };

    const install = b.addInstallArtifact(lib, .{
        .dest_dir = .{ .override = .prefix },
        .dest_sub_path = b.fmt("lib/myzig.{s}", .{dlextext}),
        .dylib_symlinks = false,
    });
    b.getInstallStep().dependOn(&install.step);
}
