# Privacy

**Private by architecture, not by promise.** There's no account with us and no server of ours. Recording, live transcription and storage run on your computer, and so does transcription unless you set up a [[transcription server|Transcription#use-your-own-transcription-server]].

![Privacy table on the website](images/landing-privacy.png)

## What can go online, and when

The app connects to the network **only when you do something that needs it**:

| What | When | Where |
| --- | --- | --- |
| Speech model download | You click **Download** / **Set up transcription** | Hugging Face (`ggerganov/whisper.cpp`) |
| Update check | Nothing for now: automatic updates are off. (0.2.0 only if you click **Check for updates** or turned on the launch check, off by default.) | GitHub Releases |
| Transcription server (app 0.2.0 and newer) | Off until you set it up. Then when you click **Transcribe**, after each recording if **Transcribe after recording** is on, or when you click **Test connection** | The server you set up (Open WebUI). It gets the **recording's speech** as WAV audio, silence left out. The test sends one second of silence. |
| GitLab sharing | You click **Upload**, **Test connection** or create issues | Your GitLab server |
| Company calendar | You open Calendar, test, detect or approve an event | Your calendar server |
| Agent chat (newer than 0.2.0) | Only when you send a message, after you connect | Anthropic, through your own Claude account. The **message you write**, plus basic details Claude Code adds. In the app, **Connect** also allows **Look changes**; with them on (you can switch them off in Settings → Chat), also the current look and the names of your saved looks. Your meetings are not shared. See [[Agent Chat#where-your-messages-go]]. |
| Fill in notes (0.4.0 and newer) | You press **Fill in notes** on a transcribed meeting. Ollama on this computer stays local; any other AI gets your **notes and the full transcript**. Noted in the network log. | The AI you chose for summaries |
| Obsidian note (0.4.0 and newer) | Off by default. The app only writes a file, with your notes and the transcript, into the vault folder you pick. The app sends nothing; if the vault is synced (Obsidian Sync or a cloud folder), that sync uploads it. | Your vault folder |
| LLM summary | You click **Summarize**. Ollama stays local; API / Open WebUI / OpenCode / Claude Code send the **transcript text** to that provider. | The endpoint you configured |

**Audio stays on your computer unless you set up a transcription server.** The other integrations send text only, and Chat itself never sends audio.

## What the app never does

- No analytics, telemetry or crash reports. Not anonymous, not opt-out: none.
- No account with us. ([[Agent Chat]] uses your own Claude account, if you connect it.)
- The built-in whisper.cpp is built without its network features (`WHISPER_CURL=OFF`, `GGML_RPC=OFF`, no server).
- The recording engine (`cpal` + `libopus`) talks only to your OS sound service (WASAPI, CoreAudio, PulseAudio/PipeWire).
- An automated test (`src/privacy.test.ts` in the app repository) fails if the code gains a new way to reach the network.

The OS web view (WebView2 / WebKit) follows your operating system's own diagnostic-data settings.

## Where secrets are stored

GitLab tokens, calendar passwords, LLM and transcription server API keys are stored only on this device, in the app's local storage.

## The website

The landing page uses cookieless Vercel Web Analytics and reads public release data from GitHub. It stores nothing on your device. See [[Legal Pages]] and [[Analytics and Download Counts]].
