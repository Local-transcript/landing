# Local Transcriber — landing page

Live at **https://transcript.sierock.com** (Vercel).

Static site, no build step, no dependencies: `install.sh` / `install.ps1` (one-line installers, served as text) + `index.html` (the short home page) + `docs.html` (served at `/docs`: tour, all features, terminal, versions, build, self-host, full FAQ) + `styles.css` + `app.js` (shared by both pages; every element is optional) + `site.js` + `assets/`.
Part of the [Local-transcript](https://github.com/Local-transcript) organization:
[`core`](https://github.com/Local-transcript/core) (the `ltcd` service, `ltc` CLI and terminal UI),
[`ui`](https://github.com/Local-transcript/ui) (the desktop app) and this site.

## Preview

    python3 -m http.server 8765    # then open http://127.0.0.1:8765

(Use a server rather than file:// so the GitHub Releases fetch works.)

Visual design follows `DESIGN.md` (Halftone Window — framed windows, pink halftone, Archivo Black + JetBrains Mono, self-hosted).

## Wiki

`wiki/` holds the GitHub wiki: the app's user manual and this site's docs, with
screenshots in `wiki/images/`. `.github/workflows/wiki-sync.yml` publishes it to the
repo's Wiki on every push to `main` that touches `wiki/` (create any first page in the
Wiki tab once so GitHub creates the wiki repo). See `wiki/Contributing-to-the-Wiki.md`.

## Downloads / binaries

The download section reads **GitHub Releases** live from two repositories and merges
them: `Local-transcript/ui` (0.2 and later) first, then the original
`GrzeskoByte/local-transcript` (0.1.x). A version found
in the first repository wins. Each version is published as one release per platform by
the app's `release.yml` workflow:

| Release tag | Files |
| --- | --- |
| `v<ver>-windows` | `LocalTranscriber_<ver>_windows_{x64,arm64}-setup.exe`, `_windows_x64.msi` |
| `v<ver>-ubuntu` | `LocalTranscriber_<ver>_linux_{amd64,arm64}.{deb,AppImage,rpm}` |

macOS is not supported: `-macos` releases and `.dmg` files are never listed, and Mac
visitors get a note saying so. The core-only packages
(`Local-transcript/core` releases) are linked from the **Terminal** section, not listed.

The page always shows the newest version: the version number, hero button and file list
all come from the API on every visit, so publishing a release updates the site with no
change here. Other tags (the app's `updater` release that holds `latest.json`) and
non-installer files (`.sig`, `SHA256SUMS.txt`) are ignored. While a new version is still
building for some platforms, each platform falls back to its newest release that has files.
Draft releases are not visible to the API, so they don't show up until published.

If GitHub is unreachable or rate-limited (60 unauthenticated requests/hour per
IP; one visit uses two), the buttons link to GitHub Releases instead. Nothing is stored on the
visitor's device (the theme picker lasts for the current page only) — see `privacy.html`.

## Analytics

`index.html` loads Vercel Web Analytics and Speed Insights from
`/_vercel/insights/script.js` and `/_vercel/speed-insights/script.js`. Both scripts
exist only on Vercel deployments, and only after **Analytics** and
**Speed Insights** are enabled in the Vercel project; elsewhere (local preview,
other hosts) they 404 harmlessly.

### Download counts

Two sources, because not every download goes through this site:

- **Clicks on this site** — `app.js` sends a Vercel custom event `Download` with
  `file` (asset name, e.g. `LocalTranscriber_0.2.0_linux_amd64.AppImage`, or
  `GitHub Releases page` for the fallback links) and `from` (`hero`,
  `recommended`, `file-list`, `release-history`, `footer-cta`, `fallback`,
  `other`). See it under **Analytics → Events** in Vercel. Custom events need a
  Vercel Pro (or Enterprise) plan; on Hobby the call is silently dropped.
- **Every download, from any source** (this site, someone linking GitHub
  directly, the in-app updater) — GitHub's per-file `download_count`, which is
  the complete total:

      for r in Local-transcript/ui GrzeskoByte/local-transcript; do
        curl -s "https://api.github.com/repos/$r/releases?per_page=100"
      done | jq -r '.[] | .assets[] | "\(.download_count)\t\(.name)"' | sort -rn

  The **Download counter** in the download section shows this live: the sum of
  `download_count` over every installer (`.exe`, `.msi`, `.AppImage`,
  `.deb`, `.rpm`) of every Windows and Linux release, so it counts installs **and** in-app updates on every
  platform (Windows and the AppImage update by re-downloading the installer
  itself). Update checks (`latest.json`) and signatures (`.sig`) are left out.
  It is hidden if GitHub can't be reached.

Neither adds cookies or device storage, and both are disclosed in `privacy.html`
§2.2–2.3. The desktop app itself stays telemetry-free.

## Legal pages

`privacy.html` (privacy policy, GDPR/LOPDGDD) and `legal.html` (aviso legal, LSSI-CE
art. 10) are bilingual (English/Spanish) and linked from the footer. Owner name and
contact email appear in both files. If the site starts collecting
anything new (cookies, localStorage, forms, other third-party scripts), update
`privacy.html` first.

## Deploy

Any static host: GitHub Pages, Netlify, Cloudflare Pages — serve the folder as-is.
