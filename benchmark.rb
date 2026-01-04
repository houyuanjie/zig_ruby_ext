#!/usr/bin/env ruby
# frozen_string_literal: true

require 'benchmark'
require_relative 'zig-out/lib/sum'

n = 1_000_000
array = (1..n).to_a

Benchmark.bmbm do |x|
  x.report('zig:') { Sum.call(array) }
  x.report('reduce:')   { array.reduce(&:+) }
  x.report('sum:')      { array.sum }
end
