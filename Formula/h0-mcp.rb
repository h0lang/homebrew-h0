class H0Mcp < Formula
  desc "Native stdio MCP server with five local tools written in H0"
  homepage "https://github.com/h0lang/h0-mcp"
  url "https://github.com/h0lang/h0-mcp/releases/download/v0.1.11/h0-mcp-linux-x64"
  sha256 "ccda9deebde49467242b9c8b5a4ba4dc5322d0867ffe05566dcb0262711ad8df"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-mcp-linux-x64" => "h0-mcp"
  end

  test do
    require "json"

    requests = [
      { jsonrpc: "2.0", id: 1, method: "initialize",
        params: { protocolVersion: "2024-11-05", capabilities: {},
                  clientInfo: { name: "homebrew-test", version: "1" } } },
      { jsonrpc: "2.0", method: "notifications/initialized" },
      { jsonrpc: "2.0", id: 2, method: "tools/list" },
      { jsonrpc: "2.0", id: 3, method: "tools/call",
        params: { name: "h0_base64", arguments: { input: "H0!" } } },
      { jsonrpc: "2.0", id: 4, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: "16" } } },
      { jsonrpc: "2.0", id: 5, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: "1,4,8,8" } } },
      { jsonrpc: "2.0", id: 6, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: "\v1" } } },
      { jsonrpc: "2.0", id: 7, method: "ping" },
      { jsonrpc: "2.0", id: 8, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: "1,,4" } } },
      { jsonrpc: "2.0", id: 9, method: "ping" },
      { jsonrpc: "2.0", id: 10, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: "1\f" } } },
      { jsonrpc: "2.0", id: 11, method: "ping" },
      { jsonrpc: "2.0", id: 12, method: "tools/call",
        params: { name: "h0_cabi_layout", arguments: { fields: " 1,\t4,\n8,\r8 " } } },
    ]
    frames = requests.map { |request| JSON.generate(request) }
    [1100, 32_000].each_with_index do |count, index|
      identifier = 13 + (index * 2)
      request = { jsonrpc: "2.0", id: identifier, method: "ping", ignored: Array.new(count, 0) }
      frame = JSON.generate(request)
      assert_operator frame.bytesize, :<, 65_536
      if count == 32_000
        frame += " " * (65_536 - frame.bytesize)
        assert_equal 65_536, frame.bytesize
      end
      decoded = JSON.parse(frame)
      assert_equal "2.0", decoded.fetch("jsonrpc")
      assert_equal identifier, decoded.fetch("id")
      assert_equal "ping", decoded.fetch("method")
      assert_equal Array.new(count, 0), decoded.fetch("ignored")
      frames << frame
      recovery = { jsonrpc: "2.0", id: identifier + 1, method: "ping" }
      frames << JSON.generate(recovery)
    end
    frames << JSON.generate({ jsonrpc: "2.0", id: 17, method: "tools/call",
                              params: { name: "h0_base64_decode", arguments: { input: "SDAh" } } })
    frames << JSON.generate({ jsonrpc: "2.0", id: 18, method: "tools/call",
                              params: { name: "h0_base64_decode", arguments: { input: "Zh==" } } })
    frames << JSON.generate({ jsonrpc: "2.0", id: 19, method: "ping" })
    payload = frames.join("\n") + "\n"
    responses = pipe_output(bin/"h0-mcp", payload, 0).lines.map { |line| JSON.parse(line) }
    assert_equal (1..19).to_a, responses.map { |response| response.fetch("id") }
    assert_equal "0.1.11", responses[0].fetch("result").fetch("serverInfo").fetch("version")
    names = responses[1].fetch("result").fetch("tools").map { |tool| tool.fetch("name") }
    assert_equal %w[h0_base64 h0_base64_decode h0_cabi_layout h0_merkle_root h0_sha256], names.sort
    assert_equal [{ "type" => "text", "text" => "SDAh" }], responses[2].fetch("result").fetch("content")
    [3, 5, 7, 9].each do |offset|
      assert_equal({ "code" => -32602, "message" => "Expected widths 1,2,4,8" }, responses[offset].fetch("error"))
      assert_equal false, responses[offset].key?("result")
    end
    [4, 11].each do |offset|
      expected = [{ "type" => "text", "text" => "size=24 offsets=[0,4,8,16]" }]
      assert_equal expected, responses[offset].fetch("result").fetch("content")
    end
    [6, 8, 10].each do |offset|
      assert_equal({}, responses[offset].fetch("result"))
    end
    (12..15).each do |offset|
      assert_equal({ "jsonrpc" => "2.0", "id" => offset + 1, "result" => {} }, responses[offset])
    end
    assert_equal [{ "type" => "text", "text" => "H0!" }], responses[16].fetch("result").fetch("content")
    expected_error = { "code" => -32602, "message" => "Expected canonical standard Base64" }
    assert_equal expected_error, responses[17].fetch("error")
    assert_equal false, responses[17].key?("result")
    assert_equal({ "jsonrpc" => "2.0", "id" => 19, "result" => {} }, responses[18])
    puts "H0 MCP 0.1.11 TOKEN-RICH/65536-BYTE FRAMES AND 2 RECOVERIES PASSED"
    puts "H0 MCP 0.1.11 BASE64 DECODE, PAD-BIT REJECTION AND RECOVERY PASSED"
  end
end
