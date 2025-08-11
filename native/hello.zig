const ruby = @cImport({
    @cInclude("ruby.h");
});

fn add_impl(a: c_long, b: c_long) c_long {
    return a + b;
}

// ruby method body: takes (self, a, b)
// ruby's c api takes function pointers -> VALUE (*)(ANYARGS)
// zig -> (...) callconv(.C) cleanly matches that signature
fn rb_add(...) callconv(.C) ruby.VALUE {
    var ap = @cVaStart();
    defer @cVaEnd(&ap);

    _ = @cVaArg(&ap, ruby.VALUE); // self
    const a_val = @cVaArg(&ap, ruby.VALUE);
    const b_val = @cVaArg(&ap, ruby.VALUE);

    const a = ruby.NUM2LONG(a_val);
    const b = ruby.NUM2LONG(b_val);
    return ruby.LONG2NUM(add_impl(a, b));
}

pub export fn Init_hello() callconv(.C) void {
    const m = ruby.rb_define_module("Hello");
    _ = ruby.rb_define_singleton_method(m, "add", rb_add, 2);
}
