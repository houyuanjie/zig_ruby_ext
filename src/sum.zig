const ruby = @cImport({
    @cInclude("ruby.h");
});

export fn Init_sum() void {
    const sum_module = ruby.rb_define_module("Sum");
    _ = ruby.rb_define_module_function(sum_module, "call", @ptrCast(&call), -1);
}

fn call(argc: c_int, argv: [*]ruby.VALUE, obj: ruby.VALUE) callconv(.c) ruby.VALUE {
    _ = argc;
    _ = obj;

    const array = argv[0];
    const len = ruby.rb_array_len(array);

    var total: i64 = 0;
    var i: usize = 0;
    while (i < len) : (i += 1) {
        const elem = ruby.rb_ary_entry(array, @intCast(i));
        const num = ruby.NUM2LONG(elem);
        total += num;
    }

    return ruby.LONG2NUM(total);
}
