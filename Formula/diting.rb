class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.16.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.0/diting-0.16.0-aarch64-apple-darwin.tar.gz"
      sha256 "5ae357acfc3edb86023bf18c06e3d4e01ac573da7e7b87c02b8b59cdfdfc7e67"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.0/diting-0.16.0-x86_64-apple-darwin.tar.gz"
      sha256 "d69c1dacefd7c7c951214e59beca2aa662bb5128c56a9fdf9de9efd7abfd85ad"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.16.0/diting-0.16.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "105b5bf14b852dd68beb1c80e51e51802d53ad5d4852b9f058111abcd8d9bb9d"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.16.0/diting-0.16.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0c76f93a2c247846e6310acc96f8df2572bef951f68b9e39fc46a248ff6e1700"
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
