class H0Md < Formula
  desc "Native Markdown to HTML converter written in H0"
  homepage "https://github.com/h0lang/h0-md"
  url "https://github.com/h0lang/h0-md/releases/download/v0.1.2/h0-md-linux-x64"
  sha256 "5f5f167cbb2858dc61f98ea21cd7c4b02e5011ec443b51935eb764835f0ad390"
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
  end
end
