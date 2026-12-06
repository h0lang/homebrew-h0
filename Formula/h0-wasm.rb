class H0Wasm < Formula
  desc "Native WebAssembly and WASI runtime written in H0"
  homepage "https://github.com/h0lang/h0-wasm"
  url "https://github.com/h0lang/h0-wasm/releases/download/v0.1.0/h0-wasm-linux-x64"
  sha256 "70aa6135cd0c41eb949f69ee685a6292774fd8da651d543728095ffa287ec1f3"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "h0-wasm-linux-x64" => "h0-wasm"
  end

  test do
    module_file = testpath/"answer.wasm"
    module_file.binwrite ["0061736d010000000105016000017f03020100070a0106616e7377657200000a06010400412a0b"].pack("H*")
    assert_equal "42\n", shell_output("#{bin}/h0-wasm answer.wasm answer")
    assert_match "export func answer -> #0", shell_output("#{bin}/h0-wasm --inspect answer.wasm")
    puts "H0 WASM installed formula: exported function and module inspection passed"
  end
end
