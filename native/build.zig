const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // build shared library from zig file that @cInclude("ruby.h")
    const lib = b.addSharedLibrary(.{
        .name = "hello",
        .root_source_file = b.path("hello.zig"),
        .target = target,
        .optimize = optimize,
    });

    // tell zig where ruby headers live
    const ruby_include = b.option([]const u8, "ruby_include", "RbConfig::CONFIG['rubyhdrdir']") orelse "";
    const ruby_arch_include = b.option([]const u8, "ruby_arch_include", "RbConfig::CONFIG['rubyarchhdrdir']") orelse "";

    if (ruby_include.len != 0) lib.root_module.addIncludePath(.{ .cwd_relative = ruby_include });
    if (ruby_arch_include.len != 0) lib.root_module.addIncludePath(.{ .cwd_relative = ruby_arch_include });

    lib.linkLibC();

    const dlextext = "so";
    const install = b.addInstallArtifact(lib, .{
        .dest_dir = .{ .override = .prefix },
        .dest_sub_path = b.fmt("hello.{s}", .{dlextext}),
        .dylib_symlinks = false,
    });

    b.getInstallStep().dependOn(&install.step);
}
