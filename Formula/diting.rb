class Diting < Formula
  desc "Single-binary Rust + V8 information engine for AI agents (no Chromium)"
  homepage "https://diting.aginx.net/"
  version "0.15.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.15.0/diting-0.15.0-aarch64-apple-darwin.tar.gz"
      sha256 "d0792274380325fc82fbc93e261bbc09f15093a463909754239670916eaacb5e"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.15.0/diting-0.15.0-x86_64-apple-darwin.tar.gz"
      sha256 "a400026c608723c721fbdcf91f1da2b4ba2ab6cf4c8edcd4ee3d6dcfbf91050b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/yinnho/diting/releases/download/v0.15.0/diting-0.15.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "cb2c61f8c6f27d53e139e1f7212428e885489866a9f555306da824c35ac305ca"
    end
    on_intel do
      url "https://github.com/yinnho/diting/releases/download/v0.15.0/diting-0.15.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d4fb777afb78848d628fc73b8486b1b059043e301c4de716b8fa3ae43aface91"
    end
  end

  def install
    bin.install "diting"
    pkgshare.install "config" if Dir.exist?("config")
  end

  def caveats
    <<~EOS
      Start the local Diting information engine (HTTP REST + CDP + native WebMCP):
        DITING_BIND=127.0.0.1:8089 diting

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
