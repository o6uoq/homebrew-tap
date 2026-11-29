require "language/node"

class OpenSlide < Formula
  desc "Scaffold open-slide presentation workspaces"
  homepage "https://github.com/1weiho/open-slide"
  url "https://registry.npmjs.org/@open-slide/cli/-/cli-2.0.1.tgz"
  sha256 "3469d6b1f4d361ac15a922cb8ffc2d94941a1bd177b48db458b8dc036459edd9"
  license "MIT"

  # Tap-only until upstream provides a Homebrew formula.

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/open-slide --version")
  end
end
