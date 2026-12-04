class H0Http < Formula
  desc "Native HTTP static-file and REST fixture server written in H0"
  homepage "https://github.com/h0lang/h0-http"
  url "https://github.com/h0lang/h0-http/releases/download/v0.1.0/h0-http-linux-x64"
  sha256 "677646a71c8dc6a0b705158444930239ac58996b1893bd6240bd37093667417b"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-http-linux-x64" => "h0-http"
  end

  test do
    require "json"
    require "net/http"
    require "timeout"

    reader = writer = connection = pid = nil
    begin
      public_root = testpath/"public"
      public_root.mkpath
      fixture = JSON.generate("fixture" => "h0-http", "client" => "homebrew") + "\n"
      (public_root/"fixture.json").write fixture
      reader, writer = IO.pipe
      executable = (bin/"h0-http").to_s
      # Port zero selects an ephemeral port; requests below use loopback with proxies disabled.
      pid = Process.spawn([executable, executable], "0", "--root", public_root.to_s,
                          in: File::NULL, out: writer, err: (testpath/"http.stderr").to_s)
      writer.close
      port_line = Timeout.timeout(12) { reader.gets }
      assert_match(/\A[0-9]+\n\z/, port_line.to_s)
      port = Integer(port_line, 10)
      assert port.between?(1, 65535)
      connection = Net::HTTP.new("127.0.0.1", port, nil)
      connection.open_timeout = 5
      connection.read_timeout = 5
      connection.write_timeout = 5
      connection.max_retries = 0

      completed = 0
      check_http = lambda do |request, status, expected, content_type|
        Timeout.timeout(5) do
          request["Connection"] = "close"
          response = connection.request(request)
          assert_equal status, response.code
          assert_equal expected, response.body
          assert_includes response["Content-Type"].to_s, content_type
          assert_equal "nosniff", response["X-Content-Type-Options"]
          assert_equal "DENY", response["X-Frame-Options"]
          completed += 1
        end
      end
      health = JSON.generate("status" => "ok", "engine" => "h0-http", "version" => "0.1.0")
      missing = JSON.generate("error" => "key not found")
      check_http.call(Net::HTTP::Get.new("/api/health"), "200", health, "application/json")
      check_http.call(Net::HTTP::Get.new("/fixture.json"), "200", fixture, "application/json")
      check_http.call(Net::HTTP::Get.new("/api/kv/brew"), "404", missing, "application/json")
      put = Net::HTTP::Put.new("/api/kv/brew")
      put["Content-Type"] = "text/plain"
      put.body = "brew-native"
      stored = JSON.generate("ok" => true, "bytes" => put.body.bytesize)
      check_http.call(put, "200", stored, "application/json")
      check_http.call(Net::HTTP::Get.new("/api/kv/brew"), "200", "brew-native", "application/octet-stream")
      deleted = JSON.generate("deleted" => true)
      check_http.call(Net::HTTP::Delete.new("/api/kv/brew"), "200", deleted, "application/json")
      check_http.call(Net::HTTP::Get.new("/api/kv/brew"), "404", missing, "application/json")
      assert_equal 7, completed
      puts "H0 HTTP formula: 7 exact status/body and security-header comparisons passed"
    ensure
      begin
        connection.finish if connection&.started?
      rescue IOError, SystemCallError
        nil
      end
      # Startup failures leave pid nil. Close each acquired IO even if another close fails.
      [reader, writer].compact.each do |io|
        io.close unless io.closed?
      rescue IOError, SystemCallError
        nil
      end
      if pid
        begin
          # A reaped child cannot be signalled later after its PID has been reused.
          unless Process.waitpid(pid, Process::WNOHANG)
            begin
              Process.kill("TERM", pid)
            rescue Errno::ESRCH
              nil
            end
            # Polling avoids an asynchronous timeout after waitpid already reaped the child.
            deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
            reaped = nil
            loop do
              reaped = Process.waitpid(pid, Process::WNOHANG)
              break if reaped

              remaining = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
              break if remaining <= 0

              sleep [0.05, remaining].min
            end
            unless reaped
              begin
                Process.kill("KILL", pid)
              rescue Errno::ESRCH
                nil
              end
              Process.waitpid(pid)
            end
          end
        rescue Errno::ECHILD
          nil
        end
      end
    end
  end
end
