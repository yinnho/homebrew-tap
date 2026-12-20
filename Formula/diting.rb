class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.17.1"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/yinnho/diting/releases/download/v0.17.1/diting-0.17.1-aarch64-apple-darwin.tar.gz"
    sha256 "6bf7c04a313e63b578348a92cbe0235eaf2e950ea85fe6c7540f3626fb0f43c5"
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.17.1/diting-0.17.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c023415e2c049d08e4ccd664e6f16d707bc638efee3f7f90fad6b10ef12732d3"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.17.1/diting-0.17.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "5679914b974f2bde0e1a51e03f1c47d2c727318ae601039db716902b92ab2ee6"
    end
  end

  def install
    bin.install "diting"
    pkgshare.install "config" if Dir.exist?("config")
  end

  def caveats
    <<~EOS
      Start the local Diting information engine (HTTP REST + CDP + Firecrawl v1/v2 + native WebMCP):
        DITING_BIND=127.0.0.1:8089 diting

      Or start the built-in 15-tool MCP JSON-RPC 2.0 stdio server (zero Node.js):
        diting mcp

      Check health & compiled capabilities:
        curl -sS http://127.0.0.1:8089/health
        curl -sS http://127.0.0.1:8089/doctor

      Docs & benchmarks: https://github.com/yinnho/diting/wiki
    EOS
  end

  test do
    require "socket"
    port = free_port
    pid = spawn({ "DITING_BIND" => "127.0.0.1:#{port}" }, "#{bin}/diting", err: "/dev/null", out: "/dev/null")
    begin
      ok = false
      60.times do
        sleep 0.5
        begin
          TCPSocket.new("127.0.0.1", port).close
          ok = true
          break
        rescue
          next
        end
      end
      assert ok, "diting did not bind within 30s"
      body = shell_output("curl -fsS http://127.0.0.1:#{port}/health")
      assert_match(/"status":"ok"/, body)
    ensure
      Process.kill("TERM", pid) rescue nil
      Process.wait(pid) rescue nil
    end
  end
end
