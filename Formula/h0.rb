require "date"
require "open3"

class H0 < Formula
  desc "Native H0 programming language compiler and bundled source tools"
  homepage "https://github.com/h0lang/h0"
  url "https://github.com/h0lang/h0/releases/download/v0.1.1/h0-native-linux-x64-2026-12-05-r3.tar.gz"
  version "0.1.1.3"
  sha256 "b765189a2bcb00de568fc14412e799ac76736f257d3627b8ae805dbb3ab8b5f7"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    libexec.install Dir["*", ".[^.]*"]
    bin.write_exec_script libexec/"h0"
  end

  test do
    # The archive root must stay intact: h0 resolves its seed and std modules
    # relative to the real wrapper path, not the user's working directory.
    calendar = libexec/"examples/calendar.h0"
    system bin/"h0", "check", calendar
    system bin/"h0", "build", calendar, "-o", testpath/"calendar"
    assert_path_exists testpath/"calendar"

    year = 2026
    expected = (1..12).map do |month|
      first = Date.new(year, month, 1)
      last = Date.new(year, month, -1).day
      text = format("      %<year>04d-%<month>02d\nSu Mo Tu We Th Fr Sa\n", year: year, month: month)
      text += "   " * first.wday
      (1..last).each do |day|
        text += format("%2d", day)
        text += if Date.new(year, month, day).saturday? || day == last
          "\n"
        else
          " "
        end
      end
      text
    end.join("\n")
    assert_equal expected, shell_output("./calendar 2026")

    # This unmodified bundled example declares std/markdown*.h0 in its
    # leading comments. Compile from testpath to exercise installed ROOT/std
    # auto-routing, then compare a small UTF-8 document's complete output.
    system bin/"h0", "build", libexec/"examples/markdown.h0", "-o", testpath/"markdown"
    assert_equal "<h1>한글 H0</h1>\n", pipe_output("./markdown", "# 한글 H0\n", 0)

    # Capture both streams through the installed wrapper, not the unpacked seed.
    bad = testpath/"bad-call.h0"
    bad.write "0 :no_such_fn\n"
    stdout, stderr, status = Open3.capture3((bin/"h0").to_s, "check", bad.to_s)
    assert_equal 2, status.exitstatus
    assert_match "error E103:", stdout
    assert_match "[hint:", stdout
    assert_empty stderr

    failed_app = testpath/"failed-app"
    %w[build run].each do |command|
      args = [(bin/"h0").to_s, command, bad.to_s]
      args += ["-o", failed_app.to_s] if command == "build"
      stdout, stderr, status = Open3.capture3(*args)
      assert_equal 2, status.exitstatus
      assert_empty stdout
      assert_match "error E103:", stderr
      assert_match "[hint:", stderr
      assert_includes stderr, bad.to_s
      refute_predicate failed_app, :exist?
    end
    puts "Native r3 installed CLI diagnostics passed: check stdout, build/run stderr, exit 2, no artifact"
  end
end
