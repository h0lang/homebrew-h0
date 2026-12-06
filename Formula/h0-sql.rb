class H0Sql < Formula
  desc "Native SQL query engine and CLI written in H0"
  homepage "https://github.com/h0lang/h0-sql"
  url "https://github.com/h0lang/h0-sql/releases/download/v0.1.0/h0-sql-linux-x64"
  sha256 "70003381ce3c4b2334028740df99f76f7163c69abe3e94f8c40f403ab23eda42"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-sql-linux-x64" => "h0-sql"
  end

  test do
    require "json"
    require "shellwords"

    query = "CREATE TABLE t (id INT, label TEXT); " \
            "INSERT INTO t VALUES (1, 'H0'), (2, 'agent'); SELECT * FROM t ORDER BY id;"
    result = shell_output("#{bin}/h0-sql --json -c #{query.shellescape}")
    assert_equal [[1, "H0"], [2, "agent"]], JSON.parse(result)
    puts "H0 SQL installed formula: create, insert, ordered JSON query passed"
  end
end
