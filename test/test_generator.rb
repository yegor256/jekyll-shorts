# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'minitest/autorun'
require 'tmpdir'
require_relative 'test__helper'
require_relative '../lib/jekyll-shorts/generator'

# Generator test.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2024-2026 Yegor Bugayenko
# License:: MIT
class JekyllShorts::GeneratorTest < Minitest::Test
  def test_simple_scenario
    Dir.mktmpdir do |home|
      post = File.join(home, '2023-01-01-hello.md')
      File.write(post, "---\ntitle: Hello\n---\n\nHello, world!")
      site = JekyllShorts::FakeSite.new(
        {
          'url' => 'https://www.yegor256.com/',
          'shorts' => {
            'permalink' => ':year:month.html'
          }
        },
        [post]
      )
      gen = JekyllShorts::Generator.new
      gen.generate(site)
    end
  end

  def test_redirect_uses_the_site_baseurl
    {
      ['https://example.com', '/blog'] => 'https://example.com/blog/hello.html',
      ['https://example.com/', '/blog/'] => 'https://example.com/blog/hello.html',
      ['https://example.com', 'blog'] => 'https://example.com/blog/hello.html',
      ['https://example.com', ''] => 'https://example.com/hello.html',
      ['https://example.com/', '/'] => 'https://example.com/hello.html',
      ['https://example.com', nil] => 'https://example.com/hello.html'
    }.each do |(url, base), expected|
      Dir.mktmpdir do |home|
        posts = File.join(home, '_posts')
        FileUtils.mkdir_p(posts)
        File.write(
          File.join(posts, '2023-01-01-hello.md'),
          "---\ntitle: Hello\npermalink: /hello.html\n---\n\nHello, world!"
        )
        site = Jekyll::Site.new(
          Jekyll.configuration(
            'source' => home,
            'destination' => File.join(home, '_site'),
            'url' => url,
            'baseurl' => base,
            'shorts' => { 'permalink' => ':year:month:day.html' },
            'quiet' => true
          )
        )
        site.process
        html = File.read(File.join(site.dest, '230101.html'))
        targets = [
          "<link rel='canonical' href='#{expected}'>",
          "<script>location='#{expected}'</script>",
          "<meta http-equiv='refresh' content='0; url=#{expected}'>",
          "<a href='#{expected}'>"
        ]

        assert_empty(targets.reject { |target| html.include?(target) }, "Baseurl: #{base.inspect}")
      end
    end
  end

  def test_two_similar_posts
    Dir.mktmpdir do |home|
      first = File.join(home, '2023-01-01-first.md')
      File.write(first, "---\ntitle: Hello\n---\n\nHello, world!")
      second = File.join(home, '2023-01-01-second.md')
      File.write(second, "---\ntitle: Hello\n---\n\nHello, world!")
      site = JekyllShorts::FakeSite.new(
        {
          'url' => 'https://www.yegor256.com/',
          'shorts' => {
            'permalink' => ':y:m:letter.html'
          }
        },
        [first, second]
      )
      gen = JekyllShorts::Generator.new
      gen.generate(site)
    end
  end
end
