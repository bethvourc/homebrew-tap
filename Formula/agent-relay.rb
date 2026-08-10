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
  version "0.7.6"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.6/relay-darwin-arm64"
      sha256 "e31882347ec04f0b95139913450d7b9a16f91d0e815efce161df59c724082b68"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.6/relay-linux-arm64"
      sha256 "18cafbd9718fe08e7548bd8b7ed79944d88a7e0de0a208a919e90f5c7ba3696d"
    end
    on_intel do
      url "https://github.com/bethvourc/agent--relay/releases/download/v0.7.6/relay-linux-x64"
      sha256 "4c2098a3df774be8b76f6295ff3ba28092d355ce254f4ccb607a958e11483389"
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
