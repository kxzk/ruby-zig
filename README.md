# ruby-zig

Demonstrations of Ruby/Zig interoperability through FFI and native extensions.

## Overview

This repository contains three approaches for calling Zig code from Ruby:

1. **fiddle/** - Using Ruby's Fiddle library to load shared objects
2. **native/** - Building Ruby native extensions with Zig
3. **native-2/** - Alternative native extension implementation

## Structure

```
ruby-zig/
├── fiddle/          # FFI approach using Fiddle
│   ├── math.zig    # Zig library with exported functions
│   ├── libmath.so  # Compiled shared object
│   └── main.rb     # Ruby caller using Fiddle
│
├── native/          # Ruby C API integration
│   ├── hello.zig   # Zig extension using Ruby C API
│   ├── build.zig   # Zig build configuration
│   └── main.rb     # Ruby caller
│
└── native-2/        # Alternative native extension
    ├── src/ext.zig  # Zig extension source
    ├── build.zig    # Build configuration
    └── main.rb      # Ruby caller
```

## Approaches

### Fiddle (FFI)

The simplest approach - compile Zig to a shared library and load it with Ruby's Fiddle:

- Zig exports C-ABI functions
- Ruby loads the .so file dynamically
- No Ruby headers or build system integration required

### Native Extensions

More integrated approach using Ruby's C API:

- Zig code includes Ruby headers via `@cImport`
- Defines Ruby modules and methods directly
- Requires proper Ruby header paths during compilation
- Produces extensions loadable with `require`

## Building

### Fiddle approach
```bash
cd fiddle
zig build-lib math.zig -dynamic -lc
ruby main.rb
```

### Native extensions
```bash
cd native
zig build -Druby_include=$(ruby -e "puts RbConfig::CONFIG['rubyhdrdir']") \
          -Druby_arch_include=$(ruby -e "puts RbConfig::CONFIG['rubyarchhdrdir']")
ruby main.rb
```

## Key Insights

- Zig's C interop makes it straightforward to create Ruby extensions
- The `callconv(.C)` and variadic function support enable clean Ruby C API integration
- Fiddle provides a simpler path for basic function calls
- Native extensions offer tighter integration at the cost of build complexity

## Three Questions to Consider

1. **Performance boundaries**: Where does the overhead of FFI calls negate Zig's performance benefits?
2. **Memory management**: How do Ruby's GC and Zig's manual memory interact at scale?
3. **Error propagation**: What's the optimal pattern for surfacing Zig errors in Ruby's exception model?
