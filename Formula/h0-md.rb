class H0Md < Formula
  desc "Native Markdown to HTML converter written in H0"
  homepage "https://github.com/h0lang/h0-md"
  url "https://github.com/h0lang/h0-md/releases/download/v0.1.3/h0-md-linux-x64"
  sha256 "251b03a9aca64748ab88e5ad3ecdf6ba62fbec9f381d7078d473e5fbab3caf20"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-md-linux-x64" => "h0-md"
  end

  test do
    markdown = "\uFEFF# H0 smoke\n\n**bold**\n"
    expected = "<h1>H0 smoke</h1>\n<p><strong>bold</strong></p>\n"
    document = testpath/"document.md"
    document.write markdown
    assert_equal expected, shell_output("#{bin}/h0-md document.md")
    assert_equal expected, pipe_output(bin/"h0-md", markdown, 0)
    cap = 64 * 1024 * 1024
    prefix = "# Start\n\n"
    suffix = "\n\n# End\n"
    data = prefix + (" " * (cap - prefix.bytesize - suffix.bytesize)) + suffix
    assert_equal cap, data.bytesize
    capacity = testpath/"capacity.md"
    capacity.write data
    html = "<h1>Start</h1>\n<h1>End</h1>\n"
    assert_equal html, shell_output("#{bin}/h0-md capacity.md")
    assert_equal html, pipe_output(bin/"h0-md", data, 0)
    (testpath/"oversize.md").write(data + " ")
    assert_equal "", shell_output("#{bin}/h0-md oversize.md", 2)
    assert_equal "", pipe_output(bin/"h0-md", data + " ", 2)
    puts "H0 MD 0.1.3 EXACT-CAP STDIN/FILE AND OVERSIZE REJECTION PASSED"
  end
end
