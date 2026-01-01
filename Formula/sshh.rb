# Homebrew formula for sshh
# To use: brew tap tekierz/tap && brew install sshh

class Sshh < Formula
  desc "Quick SSH connection manager with interactive menu"
  homepage "https://github.com/tekierz/sshh"
  url "https://github.com/tekierz/sshh/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "REPLACE_WITH_ACTUAL_SHA256"
  license "MIT"
  head "https://github.com/tekierz/sshh.git", branch: "main"

  def install
    bin.install "bin/sshh"
    bash_completion.install "share/completions/sshh.bash" => "sshh"
    zsh_completion.install "share/completions/sshh.zsh" => "_sshh"
    fish_completion.install "share/completions/sshh.fish"
  end

  test do
    assert_match "sshh version", shell_output("#{bin}/sshh version")
  end
end
