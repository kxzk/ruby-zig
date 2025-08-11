export fn add(a: i32, b: i32) i32 {
    return a + b;
}

export fn process_array(ptr: [*]f64, len: usize) f64 {
    var sum: f64 = 0;
    for (ptr[0..len]) |val| {
        sum += val;
    }

    return sum;
}
