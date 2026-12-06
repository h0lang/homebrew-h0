class H0Zip < Formula
  desc "Native ZIP archive CLI written in H0"
  homepage "https://github.com/h0lang/h0-zip"
  url "https://github.com/h0lang/h0-zip/releases/download/v0.1.0/h0-zip-linux-x64"
  sha256 "a5aaa316375fbbe4fba3550aac7c2d406924180c5c5053d42078155fd0b8cfa0"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-zip-linux-x64" => "h0-zip"
  end

  test do
    require "json"
    require "zlib"

    payload = "Hello H0\n" * 2048
    (testpath/"hello.txt").write payload
    system bin/"h0-zip", "a", "roundtrip.zip", "hello.txt"
    assert_match "CRC-32 passed", shell_output("#{bin}/h0-zip t roundtrip.zip")
    assert_equal payload, shell_output("#{bin}/h0-zip p roundtrip.zip hello.txt")
    entries = JSON.parse(shell_output("#{bin}/h0-zip l --json roundtrip.zip"))
    assert_equal 1, entries.length
    assert_equal "hello.txt", entries.first.fetch("name")
    assert_equal payload.bytesize, entries.first.fetch("size")
    assert_equal 8, entries.first.fetch("method")
    assert_equal format("%08x", Zlib.crc32(payload)), entries.first.fetch("crc32")
    puts "H0 ZIP installed formula: DEFLATE, full-byte extraction, listing and reference CRC passed"
  end
end
