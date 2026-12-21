require "simplecov"
SimpleCov.start do
  minimum_coverage 90
  add_filter "/test/"
end


$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "grapethor"

require "minitest/autorun"
ENV['THOR_COLUMNS'] = '80'

require "minitest/reporters"
Minitest::Reporters.use! Minitest::Reporters::DefaultReporter.new
