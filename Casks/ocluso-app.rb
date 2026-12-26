cask "ocluso-app" do
  version "0.16.0"
  sha256 "8e2eda8826412e501dfb41ae3bdd6131abee07dfb8e40179af638c27ff4e0313"

  url "https://github.com/ocluso/ocluso/releases/download/v#{version}/Ocluso.zip"
  name "Ocluso"
  desc "Menu bar app that keeps API keys out of files, chats and logs"
  homepage "https://ocluso.com/"

  depends_on macos: :sonoma

  app "Ocluso.app"
  # The CLI inside the app, so that the formula is not needed. If it is installed, its CLI stays.
  binary "#{appdir}/Ocluso.app/Contents/Resources/ocluso"

  # ~/.config/ocluso is left alone: it lists the keys in your keychain.
  # Run ocluso teardown before you uninstall.
end
