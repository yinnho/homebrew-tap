class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.16.4"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.4/diting-0.16.4-aarch64-apple-darwin.tar.gz"
      sha256 "f17102a2359074af36c55be272bff5d1cf342ada93a96f3a2e88bab55663d5bb"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.4/diting-0.16.4-x86_64-apple-darwin.tar.gz"
      sha256 "332c7fb921b416ffcf755d4eb5f6f570bdf0612e811a58d34ad9b9d836087095"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.4/diting-0.16.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "4d1cb7e9b1833b70d9b6ab9bee6c50d87667dd7628fe196209103a05241feb6a"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.4/diting-0.16.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b3b30dbbf188e8d737d2966112d2d565efbba114499976ee3e0b6b41d1ef3e7f"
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
