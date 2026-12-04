class H0Redis < Formula
  desc "Native RESP2 key-value server written in H0"
  homepage "https://github.com/h0lang/h0-redis"
  url "https://github.com/h0lang/h0-redis/releases/download/v0.2.0/h0-redis-linux-x64"
  sha256 "342e2004ef066107be6757081a9f4342d12798888e3ab072b7bcfdb4b9726e90"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-redis-linux-x64" => "h0-redis"
  end

  test do
    require "socket"
    require "timeout"

    reader = writer = connection = pid = nil
    begin
      reader, writer = IO.pipe
      executable = (bin/"h0-redis").to_s
      # No arguments: the released server binds loopback port zero and prints its port.
      pid = Process.spawn([executable, executable], in: File::NULL, out: writer,
                          err: (testpath/"redis.stderr").to_s)
      writer.close
      port_line = Timeout.timeout(12) { reader.gets }
      assert_match(/\A[0-9]+\n\z/, port_line.to_s)
      port = Integer(port_line, 10)
      assert port.between?(1, 65535)
      connection = Socket.tcp("127.0.0.1", port, connect_timeout: 5)

      check_resp = lambda do |words, expected|
        Timeout.timeout(5) do
          payload = "*#{words.length}\r\n" + words.map { |word| "$#{word.bytesize}\r\n#{word}\r\n" }.join
          connection.write(payload)
          assert_equal expected, expected.map { connection.gets }
        end
      end
      check_resp.call(["PING"], ["+PONG\r\n"])
      check_resp.call(["SET", "h0", "ok"], ["+OK\r\n"])
      check_resp.call(["GET", "h0"], ["$2\r\n", "ok\r\n"])
      check_resp.call(["HSET", "hash-smoke", "f1", "v1", "f2", "v2"], [":2\r\n"])
      check_resp.call(["HGET", "hash-smoke", "f1"], ["$2\r\n", "v1\r\n"])
      check_resp.call(["HLEN", "hash-smoke"], [":2\r\n"])
      check_resp.call(["SELECT", "1"], ["+OK\r\n"])
      check_resp.call(["GET", "h0"], ["$-1\r\n"])
      check_resp.call(["SELECT", "0"], ["+OK\r\n"])
      check_resp.call(["GET", "h0"], ["$2\r\n", "ok\r\n"])
    ensure
      # Startup failures leave pid nil. Close each acquired IO even if another close fails.
      [connection, reader, writer].compact.each do |io|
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
