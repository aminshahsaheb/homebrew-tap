#!/bin/bash
# Regenerates Casks/cleardesk.rb from the latest ClearDesk release.
# Run it after every ClearDesk release, then commit and push.
#
# Usage:  bash scripts/update-cask.sh
set -euo pipefail

cd "$(dirname "$0")/.." || exit 1

REPO="aminshahsaheb/cleardesk"
JSON="$(curl -fsSL "https://github.com/$REPO/releases/latest/download/latest.json")"

VERSION="$(printf '%s\n' "$JSON" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
SHA="$(printf '%s\n' "$JSON" | sed -n 's/.*"sha256"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F]*\)".*/\1/p')"

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Could not read a plain version (x.y.z) from latest.json, got: '$VERSION'" >&2
  exit 1
fi
if [[ ! "$SHA" =~ ^[0-9a-fA-F]{64}$ ]]; then
  echo "Could not read a SHA-256 from latest.json, got: '$SHA'" >&2
  exit 1
fi

mkdir -p Casks
cat > Casks/cleardesk.rb <<CASK
cask "cleardesk" do
  version "$VERSION"
  sha256 "$SHA"

  url "https://github.com/$REPO/releases/download/v#{version}/ClearDesk.zip"
  name "ClearDesk"
  desc "Floating glass button that hides and shows your desktop icons"
  homepage "https://github.com/$REPO"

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
CASK

echo "Wrote Casks/cleardesk.rb for ClearDesk $VERSION"
