class Ocluso < Formula
  desc "Keeps API keys out of files, chats and logs; commands and AI agents can use them"
  homepage "https://ocluso.com/"
  version "0.15.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.15.0/ocluso_0.15.0_darwin_arm64.tar.gz"
      sha256 "73cbddd52025ac93f276ac172b2b7c850d09019e82f0e8837ac49e6d11259426"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.15.0/ocluso_0.15.0_darwin_amd64.tar.gz"
      sha256 "c111820e84d4e2f8d1bc4b7118f2392740cd066bdb1c0e82f4fd34644e96a377"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.15.0/ocluso_0.15.0_linux_arm64.tar.gz"
      sha256 "f7f1756205a356f96604203764a7784107b40c30d45ef8cbc3ca265ab6fdd87a"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.15.0/ocluso_0.15.0_linux_amd64.tar.gz"
      sha256 "e3ae7b17c1726be8574c9e374f85b4409ffa73920a836e76a0136b2c2677e776"
    end
  end

  def install
    bin.install "ocluso"
    libexec.install "ocluso-touch-id" if OS.mac?
    man1.install "ocluso.1"
    generate_completions_from_executable(bin/"ocluso", "completion")
  end

  def caveats
    <<~EOS
      Set everything up (it shows the plan first):
        ocluso
      Before uninstalling, undo that with this; it lists what still needs ocluso:
        ocluso teardown
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocluso version")
  end
end
