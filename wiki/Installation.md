# Installation

Local Transcriber is free and needs no account. Download it from the **Download** section of [transcript.sierock.com](https://transcript.sierock.com/#download) or straight from [GitHub Releases](https://github.com/Local-transcript/ui/releases).

> **macOS is not supported.** Local Transcriber runs on Windows and Linux.
>
> **Coming from 0.1.x?** 0.2 moved to the [Local-transcript](https://github.com/Local-transcript) organization, so the 0.1 app won't offer it as an update. Install it once by hand; your meetings, recordings and settings are imported on first launch.

## One-line install

```sh
# Linux: AppImage + ltc → ~/.local/bin, a menu entry, no sudo
curl -fsSL https://transcript.sierock.com/install.sh | sh
# or: … | sh -s -- --deb   (--rpm, --core, --version 0.2.0, --download-only)
```

```powershell
# Windows (PowerShell): runs the installer, no admin needed
irm https://transcript.sierock.com/install.ps1 | iex
# options, set before running: $env:LT_INSTALL = 'msi' | 'core'; $env:LT_VERSION = '0.2.0'; $env:LT_DOWNLOAD_ONLY = '1'
```

Both scripts only talk to GitHub. They download the newest release, check it against the release's `SHA256SUMS.txt`, and stop without installing anything if it doesn't match. `--core` / `'core'` installs only `ltcd` + `ltc` (see [Command line only](#command-line-only-no-desktop-app)) and needs a release of the core packages. The steps below install the app by hand.

**The `ltc` command:** the Linux one-line install, the `.deb` and the `.rpm` give you `ltc` in the terminal. An AppImage you downloaded yourself doesn't yet: run the file itself, `./LocalTranscriber_<ver>_linux_amd64.AppImage --cli ls`. Windows doesn't yet either: run `local-transcribe.exe --cli ls` from the app's install folder (`%LOCALAPPDATA%\Local Transcribe`, or `%ProgramFiles%\Local Transcribe` with the MSI). An `ltc` you already had is kept. See [[Command Line]], also for removing the launcher.

## System requirements

| Platform | Requirement |
| --- | --- |
| Windows | Windows 10 or 11 (x64 or ARM64), with the WebView2 runtime (already installed on Windows 10/11) |
| Linux | x86_64 or ARM64 with `webkit2gtk-4.1` (Ubuntu 22.04+, Debian, Fedora, openSUSE…) |

Disk space: the app itself is small (about 10–80 MB depending on the package). The default speech model downloads once on first use and is about **550 MB**.

## 1. Pick your download

Open the website and scroll to **Download** (or click **Download for <your OS>** at the top). The site detects your operating system and processor and marks the best file **Recommended**. You can switch platforms with the **Windows / Linux** tabs.

| Platform | File | Best for |
| --- | --- | --- |
| Windows | `LocalTranscriber_<ver>_windows_x64-setup.exe` | Most PCs |
| Windows | `LocalTranscriber_<ver>_windows_arm64-setup.exe` | ARM laptops (Snapdragon) |
| Windows | `LocalTranscriber_<ver>_windows_x64.msi` | Managed / Intune / silent installs |
| Linux | `…_linux_amd64.deb` / `…_linux_arm64.deb` | Debian, Ubuntu, Mint |
| Linux | `…_linux_amd64.AppImage` / `…_linux_arm64.AppImage` | Any distro |
| Linux | `…_linux_amd64.rpm` / `…_linux_arm64.rpm` | Fedora, RHEL, openSUSE |

> If the site can't reach GitHub, the buttons send you to the GitHub Releases page instead. Download from there.

## 2. Install

### Windows

![Download section, Windows tab](images/landing-download-win.png)

1. Run the `-setup.exe`. It installs in seconds.
2. If SmartScreen appears, choose **More info → Run anyway** (builds are not code-signed yet).
3. For IT deployments, use the MSI silently:

   ```bat
   msiexec /i "LocalTranscriber_<ver>_windows_x64.msi" /qn
   ```

### Linux

![Download section, Linux tab](images/landing-download-linux.png)

```sh
# Debian / Ubuntu / Mint
sudo apt install ./LocalTranscriber_<ver>_linux_amd64.deb

# Fedora / RHEL / openSUSE
sudo dnf install ./LocalTranscriber_<ver>_linux_amd64.rpm

# AppImage: no install needed
chmod +x LocalTranscriber_<ver>_linux_amd64.AppImage && ./LocalTranscriber_<ver>_linux_amd64.AppImage
```

Only the **AppImage** can update itself in the app. `.deb` and `.rpm` installs get a download link when a new version is out (see [[Updates]]).

## 3. Verify your download (optional)

Each file in the download list shows the start of its SHA-256 checksum, with a copy button. Each release also includes `SHA256SUMS.txt`. Compare it with:

| OS | Command |
| --- | --- |
| Windows | `certutil -hashfile <file> SHA256` |
| Linux | `sha256sum <file>` |

## Older versions

Every version and every file is listed under **All binaries & versions** on the website. You can filter it by platform. See [[Website Tour#all-binaries--versions]].

## Command line only (no desktop app)

For servers and terminal-only setups, install the **core packages** from [Local-transcript/core releases](https://github.com/Local-transcript/core/releases): `ltcd` (the service), `ltc` (CLI + terminal UI), the whisper.cpp engine and speaker detection.

| Platform | File |
| --- | --- |
| Linux | `local-transcript-core-<ver>-linux-{amd64,arm64}.tar.gz` — unpack anywhere, keep the files together |
| Debian / Ubuntu | `local-transcript-core-<ver>-linux-{amd64,arm64}.deb` — `sudo apt install ./<file>`; puts `ltc` and `ltcd` on your PATH |
| Windows | `local-transcript-core-<ver>-windows-{x64,arm64}.zip` |

See [[Command Line]].

## Build from source

The core needs Rust; the desktop app also needs Node 20+ and the [Tauri prerequisites](https://tauri.app/start/prerequisites/) for your OS.

```sh
# the core: service + CLI + terminal UI
git clone https://github.com/Local-transcript/core
cd core && cargo build --release      # → target/release/ltcd, ltc

# the desktop app (bundles the core)
git clone https://github.com/Local-transcript/ui
cd ui && npm install --ignore-scripts
scripts/build-core.sh x86_64-unknown-linux-gnu
npm run tauri:build                   # installers → src-tauri/target/release/bundle/
```

Next: [[Getting Started]]
