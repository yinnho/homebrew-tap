class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.16.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.1/diting-0.16.1-aarch64-apple-darwin.tar.gz"
      sha256 "0f83b274ddfd40b3f809b6ed5b99699f21c93b66340d085dc4a9ee449bc910e4"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.1/diting-0.16.1-x86_64-apple-darwin.tar.gz"
      sha256 "b4717227c714cce06e46e677b423515bfbb7a6edc929aadda983ea242962197d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.1/diting-0.16.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9622819d6ac1af05761415ec902e10450ccc4cd70e7a2d808d31628bbc3be205"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.1/diting-0.16.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c377f8b8c95b56dbd94ddee8440629dc54ba025ac3abdb886a5e6d5592865540"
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
