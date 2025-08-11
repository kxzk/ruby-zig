require 'fiddle'

lib = Fiddle.dlopen('./libmath.so')

add = Fiddle::Function.new(
  lib['add'],
  [Fiddle::TYPE_INT, Fiddle::TYPE_INT],
  Fiddle::TYPE_INT
)

puts add.call(5, 3)
