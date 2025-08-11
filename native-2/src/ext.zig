const std = @import("std");
const c = @cImport({
    @cInclude("ruby.h");
});

fn hi(...) callconv(.C) c.VALUE {
    var ap = @cVaStart();
    defer @cVaEnd(&ap);

    const self = @cVaArg(&ap, c.VALUE);
    _ = self;

    return c.rb_str_new_cstr("Hello from Zig!\n");
}

export fn Init_myzig() callconv(.C) void {
    c.rb_define_global_function("zig_hi", hi, 0);
}
