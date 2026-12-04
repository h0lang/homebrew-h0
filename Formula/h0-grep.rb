class H0Grep < Formula
  desc "Native text search with fixed strings and BRE/ERE patterns"
  homepage "https://github.com/h0lang/h0-grep"
  url "https://github.com/h0lang/h0-grep/releases/download/v0.2.2/h0-grep-linux-x64"
  sha256 "e17e0f6a1b4d4796c53d6d8f2c01c63cfaee4f4c09b65c1af13656f0dd10340e"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-grep-linux-x64" => "h0-grep"
  end

  test do
    assert_equal "h0-grep 0.2.2\n", shell_output("#{bin}/h0-grep --version")
    (testpath/"records.txt").write("ready\nerror 17\nerror 23\n한글 H0\n")
    assert_equal "한글 H0\n", shell_output("#{bin}/h0-grep -F H0 records.txt")
    assert_equal "error 17\nerror 23\n", shell_output("#{bin}/h0-grep -E '^error [0-9]+$' records.txt")
    assert_equal "error 17\n", shell_output("#{bin}/h0-grep -m 1 error records.txt")
    assert_equal "", shell_output("#{bin}/h0-grep absent records.txt", 1)
  end
end
