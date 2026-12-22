class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.18.2"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/yinnho/diting/releases/download/v0.18.2/diting-0.18.2-aarch64-apple-darwin.tar.gz"
    sha256 "e61bdd124b0b47c21931d107cee360bfab52739406ee7f310fdc90dfdb78e9fd"
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.18.2/diting-0.18.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "5d6d1a1cec7fce126635e8910cafdd6585375fddcd675b86d011d28267dc9559"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.18.2/diting-0.18.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "28df059695a58535fb443c87dc46e2d6ab8305ffea5215270031c6a84dbf0738"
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
