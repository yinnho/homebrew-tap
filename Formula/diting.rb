class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.16.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.2/diting-0.16.2-aarch64-apple-darwin.tar.gz"
      sha256 "5c7cc648dd10f6b6af05322030828cdb58ee5d082402105fb5a639d7a23b68c5"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.2/diting-0.16.2-x86_64-apple-darwin.tar.gz"
      sha256 "c9f98c5700a290215b0617332cfdfd06b0154e883d2c44af9f49cbc01767b55d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.2/diting-0.16.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8e4a471a0de7d9a2e13b2215b7eff067e472d1e282f863e486feb86315b159c4"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.2/diting-0.16.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e627e5cc39fc15b93b78cc992ec42b1ba7701b9c48bb94ef0ea4d838da80e397"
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
