# Homebrew formula template — rendered by packaging/homebrew/render.py.
#
# Substitutions (Python `Template`-style $NAME):
#   $VERSION
#   $URL_MACOS_ARM64  $SHA_MACOS_ARM64
#   $URL_LINUX_X64    $SHA_LINUX_X64
#   $URL_LINUX_ARM64  $SHA_LINUX_ARM64
#
# Intel macOS is intentionally absent — GitHub deprecated macos-13 in 2026,
# so we no longer build a darwin-x64 binary. Intel-Mac users install via
# the curl one-liner at agent-relay.dev (it falls back to uv).
class AgentRelay < Formula
  desc "Local-first CLI for handing AI coding sessions between agents without losing context"
  homepage "https://agent-relay.dev"
  version "0.8.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.8.0/relay-darwin-arm64"
      sha256 "565482471e1678f74b40d9934187b93a83194cab53cb4bae4a51b911f72e7f11"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.8.0/relay-linux-arm64"
      sha256 "5ba764ba9e2266995d1bb0d495e00432c9a364d64ba393acb430c790effdd3e7"
    end
    on_intel do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.8.0/relay-linux-x64"
      sha256 "e75ba565b9a9cf21cf5c821aa6da2e3ce337549b4fa9c2570dea58fab9b3c00d"
    end
  end

  def install
    # PyInstaller binaries arrive as a single executable file. We rename to
    # `relay` so users can run either `agent-relay` (the homebrew formula
    # name) or `relay` (the canonical short command).
    Dir.glob("relay-*").each do |downloaded|
      bin.install downloaded => "relay"
    end
    # Alias so existing PyPI-style invocations keep working.
    bin.install_symlink bin/"relay" => "agent-relay"
  end

  def caveats
    <<~EOS
      To wire local hooks, the daemon, and automatic rate-limit handoffs, run:
        relay install

      Then start the Relay REPL:
        relay

      If Relay cannot infer your preferred fallback chain, configure it with:
        relay install --handoff-order claude codex
    EOS
  end

  test do
    assert_match "agent-relay", shell_output("#{bin}/relay --help")
  end
end
