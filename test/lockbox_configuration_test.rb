# frozen_string_literal: true

require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'securerandom'

# Exercise startup without booting Rails or touching any stored push.
class LockboxConfigurationTest < Minitest::Test
  INITIALIZER = File.expand_path('../config/initializers/lockbox.rb', __dir__)
  PROBE = <<~RUBY
    module Lockbox
      class << self
        attr_accessor :master_key
      end
    end
    load ARGV.fetch(0)
    abort 'configured key changed' unless Lockbox.master_key == ENV.fetch('PWPUSH_MASTER_KEY')
  RUBY

  def probe(key)
    Open3.capture3({ 'PWPUSH_MASTER_KEY' => key }, RbConfig.ruby, '-e', PROBE, INITIALIZER)
  end

  def test_missing_key_prevents_startup
    _output, error, status = probe(nil)
    refute status.success?
    assert_includes error, 'KeyError'
  end

  def test_malformed_key_prevents_startup
    ['', 'not-a-key', 'a' * 63, 'g' * 64].each do |key|
      _output, error, status = probe(key)
      refute status.success?
      assert_includes error, 'ArgumentError'
    end
  end

  def test_explicit_instance_key_is_preserved
    [SecureRandom.hex(32), SecureRandom.hex(32).upcase].each do |key|
      output, error, status = probe(key)
      assert status.success?, error
      assert_empty output
    end
  end
end
