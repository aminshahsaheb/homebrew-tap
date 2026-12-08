cask "cleardesk" do
  version "1.3.0"
  sha256 "9de3e7454ced84516286b112d550a259e0c396eba783c8e071e2680cb2fdd642"

  url "https://github.com/aminshahsaheb/cleardesk/releases/download/v#{version}/ClearDesk.zip"
  name "ClearDesk"
  desc "Floating glass button that hides and shows your desktop icons"
  homepage "https://github.com/aminshahsaheb/cleardesk"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "ClearDesk.app"

  # ClearDesk is signed ad hoc and is not notarized (there is no paid Apple Developer account behind it).
  # macOS blocks the first launch of a quarantined download, so clear the flag from the app this cask
  # has just installed. That is the only command this cask runs.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/ClearDesk.app"]
  end

  zap trash: [
    "~/Library/Logs/ClearDesk",
    "~/Library/Preferences/io.github.aminshahsaheb.cleardesk.plist",
  ]
end
