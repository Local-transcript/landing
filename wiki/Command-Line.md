# Command Line

Since 0.2, Local Transcriber has two parts:

- **The core** (`ltcd`): a background service that records, stores and transcribes. It keeps working when the window is closed. It listens on a local socket only (no network port).
- **Clients**: the desktop app, and `ltc`, the command line with a terminal UI. They share the same meetings and settings: start a recording in the terminal, stop it in the app.

## Getting `ltc`

| You have | Run |
| --- | --- |
| Linux: the one-line install ([[Installation#one-line-install]]), the `.deb` or the `.rpm` | `ltc <command>`, `ltc tui` |
| Windows, or an AppImage you downloaded yourself | No `ltc` command yet: `local-transcribe --cli <command>` and `local-transcribe tui`. AppImage: `./LocalTranscriber_<ver>_linux_amd64.AppImage --cli ls` |
| The core packages ([[Installation#command-line-only-no-desktop-app]]) | `ltc <command>`, `ltc tui` |

The one-line install adds a small launcher, `~/.local/bin/ltc`, that hands everything to `local-transcribe --cli`. If you already have another `ltc`, it keeps yours and adds none: use `local-transcribe --cli`. To remove the launcher (this deletes it only if it is ours):

```sh
grep -q local-transcriber-ltc-launcher ~/.local/bin/ltc && rm ~/.local/bin/ltc
```

`ltc` starts the core when it isn't running. `ltc service install` starts it at login instead (systemd user unit on Linux, a logon task on Windows).

## Everyday commands

```sh
ltc record start --mode dual     # mic + computer sound; Ctrl+C stops and saves
ltc record start --detach       # return at once; the core keeps recording
ltc record pause | resume | stop
ltc ls                           # meetings
ltc show <id>                    # transcript, summary
ltc search "roadmap"             # titles and transcripts
ltc transcribe <id>              # progress; Ctrl+C cancels
ltc summarize <id>
ltc export <id> --format md      # md, txt, json or audio
ltc models ls                    # catalogue; ltc models use <name>
ltc devices                      # microphones and outputs
ltc status
```

Output is text in a terminal and JSON when piped (or with `--json`), so the commands work in scripts. `ltc --help` lists everything; `ltc --skill` prints a manual written for coding agents.

Every API method is also a command: `ltc <namespace>` lists a namespace's methods, and `ltc <namespace> <method> --flag value` calls one (for example `ltc gitlab upload --meeting-id <id> --what summary`).

## Terminal UI

`ltc tui` (or `local-transcribe tui`) is the app in a terminal:

- **Meetings**: status tabs (`Tab`), search (`/`), new recording (`n`), open (`Enter`), delete (`d`), models (`m`).
- **Recording room**: level meters, live transcript, pause (`p`/`Space`), stop (`x`/`Enter`). It attaches to a recording that is already running.
- **Meeting**: transcript and summary; transcribe (`t`), cancel (`c`), summarize (`s`), export to Markdown (`e`), rename (`r`).
- **Models**: download with progress, pick the one in use.

`q` goes back or quits. Quitting while recording leaves the recording running in the core.
