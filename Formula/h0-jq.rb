class H0Jq < Formula
  desc "Native JSON query command-line tool written in H0"
  homepage "https://github.com/h0lang/h0-jq"
  url "https://github.com/h0lang/h0-jq/releases/download/v0.2.4/h0-jq-linux-x64"
  sha256 "88f1d9a2864d429d590e8083294b15d75968d867b9b0f6e40a1c0ce840429b8d"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-jq-linux-x64" => "h0-jq"
  end

  test do
    assert_equal "3\n", pipe_output("#{bin}/h0-jq '.items | length'", '{"items":[1,2,3]}')
    assert_equal "3\n", pipe_output("#{bin}/h0-jq 'length'", '"한글😀"')
    assert_equal "[\"a\",\"z\"]\n", pipe_output("#{bin}/h0-jq -c keys", '{"z":1,"a":2}')
  end
end
