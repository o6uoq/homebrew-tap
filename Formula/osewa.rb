class Osewa < Formula
  desc "Persistent remote terminals over QUIC and TLS WebSocket"
  homepage "https://osewa.dev"
  version "0.1.9"
  license "Apache-2.0"
  preserve_rpath

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/rjyo/osewa/releases/download/v0.1.9/osewa-darwin-amd64.gz"
      sha256 "6b9feb027f336b37603498d707e83be55cffbf21e2caebadcedfe734fae9f653"
    end

    if Hardware::CPU.arm?
      url "https://github.com/rjyo/osewa/releases/download/v0.1.9/osewa-darwin-arm64.gz"
      sha256 "1a99f0df139ee9003384c2db44b72938acba02d25f82908dc19155efaf273340"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/rjyo/osewa/releases/download/v0.1.9/osewa-linux-amd64.gz"
      sha256 "c11a96b378621d0db5ae8bcde38ccbdd0c9c8ba05a706bed0ba5bc79fd6bb012"
    end

    if Hardware::CPU.arm?
      url "https://github.com/rjyo/osewa/releases/download/v0.1.9/osewa-linux-arm64.gz"
      sha256 "f24e56717137de202e8fe577a72a1654ddd9f782f969a24df1d2d9c33ab31a3b"
    end
  end

  def install
    # The release is a gzipped executable without file permissions.
    executable = Pathname(File.basename(stable.url, ".gz"))
    executable.chmod 0755
    bin.install executable => "osewa"
  end

  def caveats
    <<~EOS
      Use brew upgrade osewa for local upgrades.
      Run osewa set auto-update off to disable Osewa's own updater.
      Use osewa update <host> to update a remote host.
      If you run a local service, rerun osewa service install with your
      original flags after upgrading to use the new executable path.
    EOS
  end

  test do
    assert_match %("osewa":"#{version}"), shell_output("#{bin}/osewa version --json")
    assert_match "login", shell_output("#{bin}/osewa --help")
  end
end
