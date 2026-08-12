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
  version "0.7.7"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.7/relay-darwin-arm64"
      sha256 "40e37571148454400ed9d673c2902151245289965123953760ced67988c6beb9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.7/relay-linux-arm64"
      sha256 "c257115c7d8772e8b7a99bc178b9a5c00e09d788d4bf5171bc6691f82e43b5a9"
    end
    on_intel do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.7/relay-linux-x64"
      sha256 "444507d368cf0dafca4744839c677765b38ca7a4d0aa39db63e2f0889aef5e83"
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
