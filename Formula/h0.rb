require "date"

class H0 < Formula
  desc "Native H0 programming language compiler and bundled source tools"
  homepage "https://github.com/h0lang/h0"
  url "https://github.com/h0lang/h0/releases/download/v0.1.1/h0-native-linux-x64-2026-12-03-r2.tar.gz"
  version "0.1.1.2"
  sha256 "96659df3da38437b8f6acc0de7df77ec9e7a3573866ed39608a044b112732cd4"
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
  end
end
