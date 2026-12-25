class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.19.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/yinnho/diting/releases/download/v0.19.0/diting-0.19.0-aarch64-apple-darwin.tar.gz"
    sha256 "ab75592afd592b408525190aff72abf8297e36300f079e2cf9b284ac6da85f5b"
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.19.0/diting-0.19.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0fd9ff72c2679559155162b7cdd847fd8eda86104b8898c0f83b195754f6a4eb"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.19.0/diting-0.19.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1e2937c973948fd8bc6201536b746f09d29f9f80848ed837a67270ecd2731c53"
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

      Or wire the built-in 16-tool MCP JSON-RPC 2.0 stdio server into your coding agent (zero Node.js):
        diting setup claude-code   # also: cursor, opencode, codex, windsurf, vscode, claude-desktop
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
