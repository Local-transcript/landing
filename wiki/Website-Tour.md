# Website Tour

A section-by-section guide to the Local Transcriber website. It has two pages of full-width bands under a sticky navigation window: the short **home page** (`/`) and **Docs** (`/docs`), which holds everything else — more features, the command line, the theme picker, all versions, the one-line install options, building from source, self-hosting and the rest of the FAQ.

> The screenshots use sample release data (version 0.1.20). The live site always shows the newest real release from GitHub.

## Navigation and hero

![Header and hero](images/landing-hero.png)

| Element | What it does |
| --- | --- |
| **Navigation window** | Home page: Brand · How it works · Features · Privacy · FAQ · **Docs** · GitHub, then **Download · free**. Docs page: Features · Terminal · Self-host · Versions · FAQ · Home, plus **Theme**. It stays at the top and highlights the section you're reading. On phones and tablets only the brand and Download stay. |
| **Hero** | "Every meeting. Every word." over an animated halftone field that follows the pointer. **Download for <your OS>** links straight to the recommended installer; **Read the docs** opens `/docs`. Below them, a **one-line install** window shows the install command for your system (`curl … | sh` on Linux, `irm … | iex` in Windows PowerShell) with a **Copy** button. Tags list the essentials and the current version (live from GitHub). |
| **App windows** | A recording window, a transcript and a summary, stacked like the app. |

## How it works

![How it works](images/landing-how-it-works.png)

Three steps: **01 Record**, **02 Transcribe**, **03 Share**.

## Features

![Features](images/landing-features.png)

Four windows on the home page: two-way capture, crash-safe recording, local LLM summaries and full-text search, then links to the rest and to self-hosting. The other five (one-click GPU, the tiered model catalog, company calendar, team sharing through GitLab, updates by hand) are on `/docs`.

## Make it yours (on /docs)

![Theme picker](images/landing-theme.png)

Brand and accent swatches (plus a custom colour) recolour the whole page and the app preview next to them — the same two controls as the app's Settings → Appearance. **Theme** in the docs navigation opens the same picker anywhere on the page. The choice lasts for the current visit only; nothing is saved on the device.

## Privacy

![Privacy](images/landing-privacy.png)

A table of exactly what can leave the user's computer, and when, plus "0 accounts · 0 servers of ours · 0 bytes of audio uploaded". The table does not yet mention the optional transcription server, which does receive audio once you set it up. Details: [[Privacy]].

## Download

![Download section](images/landing-download-full.png)

- **Release row**: newest version and release date. The lamp turns grey while loading or when offline.
- **Platform tabs**: **Windows / Linux** (Mac visitors get a note: macOS is not supported). Your platform is tagged **you**. Use the arrow keys to move between tabs.
- **Lead strip**: what we detected ("We think you're on Linux") and the big download button for the recommended file (picked by OS and CPU).
- **File rows**: every file for that platform in the newest version, with package, architecture, size, **Download** and **Copy SHA-256**.
- **Install**: numbered steps for the recommended file. Commands have a **Copy** button.
- **Side windows**: *install once*, *transcription built in*, *verify* (the right checksum command for the selected OS) and the download counter.
- **On a phone**: a note explains the app runs on a computer, with **Send me the link** (share sheet, or copy).

Per-platform views:

| Windows | Linux |
| --- | --- |
| ![](images/landing-download-win.png) | ![](images/landing-download-linux.png) |

### Download counter (on /docs)

![Download counter](images/landing-download-counter.png)

The total number of downloads across every release, as counted by GitHub. It's hidden if GitHub can't be reached. See [[Analytics and Download Counts]].

### All binaries & versions (on /docs)

![All binaries and versions](images/landing-all-versions.png)

Every version, newest first. The latest one is expanded. Each version lists every binary (platform, package, architecture, file, size, **Get**) and links to each platform's release notes. Use **All / Windows / Linux** to filter.

### Build from source (on /docs)

![Build from source](images/landing-build-from-source.png)

Commands to clone and build the app, and to plug in your own GPU engine.

### When GitHub can't be reached

![Offline fallback](images/landing-download-offline.png)

A notice appears, and every button links to the GitHub Releases page instead.

## FAQ

![FAQ](images/landing-faq.png)

Four questions on the home page and eight more on `/docs`, each expanding when clicked, followed by a link to this documentation. The same answers are in [[FAQ]].

## Footer

![Footer](images/landing-footer.png)

Copyright and the MIT license, then Download · Releases · Docs · Source · **Privacy** · **Legal notice**.

## On a phone

<img src="images/landing-mobile.png" alt="Landing page on a phone" width="320">

The layout adapts to phones, tablets, laptops and ultrawide screens. The page never scrolls sideways.
