class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.17.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.17.0/diting-0.17.0-aarch64-apple-darwin.tar.gz"
      sha256 "b396db3cbad43f5a4c58c9cdb2c562fab44c74b17d6e1b397976cc5f77bb8694"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.17.0/diting-0.17.0-x86_64-apple-darwin.tar.gz"
      sha256 "0bfb7e4f49cff309dee53b6a4f22542835ddcd1e5d2be89fcaa6f7680883edb2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.17.0/diting-0.17.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b3a124fc20135ad836d414bc8cc42be4edd848b16a40c50c442dacf8bc4dc978"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.17.0/diting-0.17.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ead04a82e81c7292fef60abb26998ea787a1c398bd5a3f64a7c9643295cc70a6"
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
