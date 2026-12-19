# Updates

**Automatic updates are off for now.** The app never checks for a new version on its own, and there is no "Update available" notice. You update by installing the new version over the old one. Your meetings, recordings and settings are kept.

## How to update

- **One-line install, again.** It always fetches the newest release:
  - Linux: `curl -fsSL https://transcript.sierock.com/install.sh | sh` (add `-s -- --deb` or `--rpm` if that's how you installed it)
  - Windows (PowerShell): `irm https://transcript.sierock.com/install.ps1 | iex`
- **Or download it** from the [website](https://transcript.sierock.com/#download) or [GitHub Releases](https://github.com/Local-transcript/ui/releases) and install it the same way as before (see [[Installation]]).

**Settings → App → Updates** says the same and has an **Open the download page** button.

**0.1.x → 0.2:** 0.2 moved to a new repository ([Local-transcript/ui](https://github.com/Local-transcript/ui)), so 0.1 apps don't see it. Install 0.2 once; your meetings, recordings and settings are imported on first launch.

## Version 0.2.0

0.2.0 still has the old **Check for updates** button and an optional launch check (off by default). There is no update feed for it to read, so it finds nothing. Update it by hand as above.
