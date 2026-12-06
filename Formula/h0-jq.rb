class H0Jq < Formula
  desc "Native JSON query command-line tool written in H0"
  homepage "https://github.com/h0lang/h0-jq"
  url "https://github.com/h0lang/h0-jq/releases/download/v0.2.5/h0-jq-linux-x64"
  sha256 "15456abcfc765ef9a7dff6e8a6d97a635c9f2843661fa4d54afb921826f55b33"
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
    cases = [
      [".a", '{"a":1,"a":2}', "2\n"],
      [".a", '{"a":1,"\u0061":2}', "2\n"],
      [".a", '{"\u0061b":7}', "null\n"],
      ["length", '{"a":1,"a":2}', "1\n"],
      ["length", "-3", "3\n"],
      ["length", '"' + ("한🔧" * 11000) + '"', "22000\n"],
      ["." + ("a" * 601), '{"\u0061' + ("a" * 600) + '":7}', "7\n"],
    ]
    cases.each_with_index do |(filter, input, expected), index|
      assert_equal expected, pipe_output("#{bin}/h0-jq -c #{filter}", input, 0)
      document = testpath/"object-#{index}.json"
      document.write input
      assert_equal expected, shell_output("#{bin}/h0-jq -c #{filter} #{document}")
    end
    puts "H0 JQ 0.2.5 INSTALLED OBJECT KEYS AND LENGTH REGRESSIONS PASSED"
  end
end
