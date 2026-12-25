class Ocluso < Formula
  desc "Keeps API keys out of files, chats and logs; commands and AI agents can use them"
  homepage "https://ocluso.com/"
  version "0.16.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.0/ocluso_0.16.0_darwin_arm64.tar.gz"
      sha256 "2d058f1cbb40042de393cead0eb75fa57b3d7c58e0f50d61713111a739bfb9eb"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.0/ocluso_0.16.0_darwin_amd64.tar.gz"
      sha256 "02ff69ad86bee8faba958fe0f624b91d2f1cf58a9015f8b7c99c138a134435b4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.0/ocluso_0.16.0_linux_arm64.tar.gz"
      sha256 "0a1b61d205a48f1b15347498f294dd3caccc82003ee419a642cdeea6ec1b7715"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.0/ocluso_0.16.0_linux_amd64.tar.gz"
      sha256 "7adae72066d5f17a496355c38dcb6a9103b700b681764fb2599d622be3bc611f"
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
