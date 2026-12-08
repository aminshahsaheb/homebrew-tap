# Homebrew tap for ClearDesk

[ClearDesk](https://github.com/aminshahsaheb/cleardesk) is a tiny floating glass button for macOS that hides and shows your desktop icons.

```bash
brew tap aminshahsaheb/tap
brew trust aminshahsaheb/tap
brew install --cask cleardesk
```

## Why `brew trust` is needed

The cask runs one command after installing, and Homebrew will not run commands from a third-party tap unless you say you trust it. The command is `xattr -dr com.apple.quarantine` on `ClearDesk.app`, and you can read it in [`Casks/cleardesk.rb`](Casks/cleardesk.rb) before you agree.

## Why a tap and not the main Homebrew repository

Homebrew's official cask repository no longer accepts apps that are not signed and notarized by Apple, and notarizing needs a paid Apple Developer account. ClearDesk is signed ad hoc, so it lives in this tap. Homebrew also removed `--no-quarantine`, so without the step above macOS would refuse to open the app the first time.

If you would rather leave macOS's check in charge, use the installer from the [ClearDesk README](https://github.com/aminshahsaheb/cleardesk#install) instead, or download the zip from the releases page and allow the app in System Settings > Privacy & Security.

## Updating

ClearDesk updates itself, so `brew upgrade` leaves it alone (the cask declares `auto_updates true`). To move the Homebrew copy to the newest release anyway:

```bash
brew upgrade --cask --greedy cleardesk
```

## For the maintainer

After every ClearDesk release:

```bash
bash scripts/update-cask.sh
git add -A
git commit -m "cleardesk: update to latest release"
git push
```

The script reads the version and checksum from the release's `latest.json` and rewrites `Casks/cleardesk.rb`.
