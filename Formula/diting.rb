class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.18.5"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/yinnho/diting/releases/download/v0.18.5/diting-0.18.5-aarch64-apple-darwin.tar.gz"
    sha256 "7a65d96851b68c6db32970bbd9e766c8be2d8de82b34c801b63393d64a3f6b90"
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.18.5/diting-0.18.5-aarch64-unknown-linux-musl.tar.gz"
      sha256 "573cdfccce1d8fa4dc34783adddb6cad8491d513dd7618cb13fc1e1698ebf3a8"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.18.5/diting-0.18.5-x86_64-unknown-linux-musl.tar.gz"
      sha256 "8dad38e24907078f7610ef96e22bf46bb70311ef79c178aff202f3c09fc77ccc"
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
