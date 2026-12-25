cask "ocluso-app" do
  version "0.15.0"
  sha256 "f4345ea8966feafaecb744796f48541f88bc12641645f59eae0ed9d9844a3544"

  url "https://github.com/ocluso/ocluso/releases/download/v#{version}/Ocluso.zip"
  name "Ocluso"
  desc "Menu bar app that keeps API keys out of files, chats and logs"
  homepage "https://ocluso.com/"

  depends_on formula: "ocluso/tap/ocluso"
  depends_on macos: :sonoma

  app "Ocluso.app"

  # ~/.config/ocluso is left alone: it lists the keys in your keychain.
  # Run ocluso teardown before you uninstall.
end
