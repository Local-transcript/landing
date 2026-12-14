# Updates

You install Local Transcriber once. After that, new versions install from inside the app.

## How it works

1. The app asks GitHub whether a newer version exists. It does this when you click **Check for updates** in **Settings → App → Updates**, and on every launch if you turn on *Check for updates when the app starts* (off by default). It sends nothing about you.
2. When an update is available, a notice appears in the sidebar.
3. Click **Update & restart**. The app downloads the update, **verifies its signature**, installs it and restarts.

Updates never install without your click. **Installing is paused while you're recording or transcribing.**

## Platform notes

| Install type | In-app update |
| --- | --- |
| Windows (`-setup.exe`) | ✅ Updates itself |
| Linux AppImage | ✅ Updates itself |
| Linux `.deb` / `.rpm` | ⬇️ Shows a **Download** button. Install the new package as described in [[Installation#linux]]. |

**0.1.x → 0.2:** 0.2 moved to a new repository ([Local-transcript/ui](https://github.com/Local-transcript/ui)), so 0.1 apps don't see it. Install 0.2 by hand once; your meetings, recordings and settings are imported on first launch. macOS stays on 0.1.28 (not supported for now).

## Manual update

You can always download the newest installer from the website or [GitHub Releases](https://github.com/Local-transcript/ui/releases) and install it over the old version. Your meetings and settings are kept.
