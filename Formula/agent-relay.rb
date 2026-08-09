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
  version "0.7.5"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.5/relay-darwin-arm64"
      sha256 "eeba013438669785c6709070938c2a0a5fcb9a7959fd650495b51c910f8c8c50"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.5/relay-linux-arm64"
      sha256 "a6134074b6470e50e464f24af720f82a5bc0e91945b831f9879968e9b20f0ed9"
    end
    on_intel do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.5/relay-linux-x64"
      sha256 "82869559553db60c1484c50851fc10a4a5a4620a9ea0b73ad54a6d73a403ce60"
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
