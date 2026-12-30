# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2018-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'minitest/autorun'
require_relative '../../lib/total'

# Linux test.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2018-2026 Yegor Bugayenko
# License:: MIT
class LinuxTest < Minitest::Test
  def test_fetch_memory_size
    skip unless RUBY_PLATFORM.include?('linux')
    linux = Total::Linux.new
    refute_nil(linux.memory)
    assert_operator(linux.memory, :>, 1024 * 1024)
  end

  def test_crashes_when_cant_detect
    skip if RUBY_PLATFORM.include?('linux')
    assert_raises(Total::CantDetect) do
      Total::Linux.new.memory
    end
  end

  def test_unreadable_memory_info
    assert_instance_of(Errno::EACCES, assert_raises(Total::CantDetect) { simulation { raise(Errno::EACCES, '/proc/meminfo') }.memory }.cause)
  end

  def test_disappearing_memory_info
    assert_instance_of(Errno::ENOENT, assert_raises(Total::CantDetect) { simulation { raise(Errno::ENOENT, '/proc/meminfo') }.memory }.cause)
  end

  def test_parses_memory_info
    assert_equal(1234 * 1024, simulation { ['MemFree: 512 kB', 'MemTotal: 1234 kB'] }.memory)
  end

  def test_missing_memory_total
    assert_raises(Total::CantDetect) { simulation { ['MemFree: 512 kB'] }.memory }
  end

  private

  def simulation(&block)
    Class.new(Total::Linux) { define_method(:meminfo, &block) }.new
  end
end
