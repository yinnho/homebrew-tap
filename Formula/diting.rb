class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.16.3"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.3/diting-0.16.3-aarch64-apple-darwin.tar.gz"
      sha256 "5f94b33f3e0c27e93a33e7b61dd1744517169c40c301c7155f9439394fd283c1"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.3/diting-0.16.3-x86_64-apple-darwin.tar.gz"
      sha256 "ed1da452ce5bf212401c8491eb932dd676f538921d69fa3a94a2b3c899d1ee05"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.3/diting-0.16.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "61b066565613dfeff9513371347d75a598a613515442f8103e2a2aa84cd02afc"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.3/diting-0.16.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "58e8a5e5226342a1436e3cbb7f1afa67ab194b42fce09064e81939873c3bdac0"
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
