# frozen_string_literal: true

require "test_helper"

class TestOverrides < Minitest::Test
  def test_overrides_are_kept_at_the_bottom_of_the_set
    gemfile = <<~GEMFILE
      source "https://rubygems.org"

      override "bar", version: :ignore_upper
      gem "qux"
      gem "corge"
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format
        source "https://rubygems.org"

        gem "corge"
        gem "qux"

        override "bar", version: :ignore_upper
      GEMFILE
    end
  end

  def test_overrides_are_sorted_with_all_first
    gemfile = <<~GEMFILE
      gem "qux"

      override "waldo", with: nil, in: "qux"
      override "bar", with: "bar-lite", in: "qux"
      override :all, required_ruby_version: :ignore_upper
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format
        gem "qux"

        override :all, required_ruby_version: :ignore_upper
        override "bar", with: "bar-lite", in: "qux"
        override "waldo", with: nil, in: "qux"
      GEMFILE
    end
  end

  def test_overrides_for_the_same_target_keep_their_order
    gemfile = <<~GEMFILE
      override :all, required_rubygems_version: nil
      override "bar", version: ">= 2.0"
      override :all, required_ruby_version: :ignore_upper
      override "bar", required_ruby_version: :ignore_upper
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format
        override :all, required_rubygems_version: nil
        override :all, required_ruby_version: :ignore_upper
        override "bar", version: ">= 2.0"
        override "bar", required_ruby_version: :ignore_upper
      GEMFILE
    end
  end

  def test_overrides_stay_in_their_group
    gemfile = <<~GEMFILE
      gem "qux"

      group :test do
        override "bar", version: :ignore_upper
        gem "corge"
      end
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format
        gem "qux"

        group :test do
          gem "corge"

          override "bar", version: :ignore_upper
        end
      GEMFILE
    end
  end

  def test_overrides_come_after_plugins_and_gems
    gemfile = <<~GEMFILE
      override "bar", version: :ignore_upper
      gem "qux"
      plugin "corge"
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format
        plugin "corge"

        gem "qux"

        override "bar", version: :ignore_upper
      GEMFILE
    end
  end

  def test_overrides_keep_trailing_comments_and_are_not_annotated
    gemfile = <<~GEMFILE
      override "rubocop", version: :ignore_upper # waiting for a release
      override "minitest", version: :ignore_upper
    GEMFILE

    with_parsed_gemfile(gemfile) do |parser|
      assert_equal <<~GEMFILE, parser.format(overwrite_comments: true)
        override "minitest", version: :ignore_upper
        override "rubocop", version: :ignore_upper # waiting for a release
      GEMFILE
    end
  end
end
