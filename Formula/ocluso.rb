class Ocluso < Formula
  desc "Keeps API keys out of files, chats and logs; commands and AI agents can use them"
  homepage "https://ocluso.com/"
  version "0.16.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.1/ocluso_0.16.1_darwin_arm64.tar.gz"
      sha256 "518bb722e78c9c61b6fa19d0d1e7575341a34b10e1a1249e5d97f25f9a8fb5d0"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.1/ocluso_0.16.1_darwin_amd64.tar.gz"
      sha256 "59d8a20f6bd3950fe9cd920dd697d0229046f801c97f9d24f251fa982f60d1d8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.1/ocluso_0.16.1_linux_arm64.tar.gz"
      sha256 "4097c9a076e80f4cf3f8f6ce4f17c00c1fc995aa4c9f0a742dbe1eb0ae0643c0"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v0.16.1/ocluso_0.16.1_linux_amd64.tar.gz"
      sha256 "6ee6ee7e0032c24f0733175c30a2725d27d4d737bf65552ec9cdd0d399319554"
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
