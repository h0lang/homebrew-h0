class H0Grep < Formula
  desc "Native text search with fixed strings and BRE/ERE patterns"
  homepage "https://github.com/h0lang/h0-grep"
  url "https://github.com/h0lang/h0-grep/releases/download/v0.2.3/h0-grep-linux-x64"
  sha256 "b0a9fc4e6a0fc154ea3e280a1fa4fb388d3013643acc54c3559f245783817a78"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-grep-linux-x64" => "h0-grep"
  end

  test do
    assert_equal "h0-grep 0.2.3\n", shell_output("#{bin}/h0-grep --version")
    (testpath/"records.txt").write("ready\nerror 17\nerror 23\n한글 H0\n")
    assert_equal "한글 H0\n", shell_output("#{bin}/h0-grep -F H0 records.txt")
    assert_equal "error 17\nerror 23\n", shell_output("#{bin}/h0-grep -E '^error [0-9]+$' records.txt")
    assert_equal "error 17\n", shell_output("#{bin}/h0-grep -m 1 error records.txt")
    assert_equal "", shell_output("#{bin}/h0-grep absent records.txt", 1)
    (testpath/"brackets.txt").write("]a\nb\n]aa]\n")
    assert_equal "]a\n]aa]\n", shell_output("#{bin}/h0-grep -Eo '[]a]+' brackets.txt")
    assert_equal "]a\n]aa]\n", shell_output("#{bin}/h0-grep -G '[]]' brackets.txt")
    assert_equal "b\n", shell_output("#{bin}/h0-grep -Eo '[^]a]+' brackets.txt")
    (testpath/"bracket-digits.txt").write("]12x3\n")
    assert_equal "]12\n3\n", shell_output("#{bin}/h0-grep -Eo '[][:digit:]]+' bracket-digits.txt")
    ["[]", "[^]"].each do |pattern|
      output = shell_output("#{bin}/h0-grep -E '#{pattern}' records.txt 2>&1", 2)
      assert_match "invalid regular expression", output
    end

  end
end
