# FAQ

![FAQ on the website](images/landing-faq.png)

**Does my audio ever get uploaded?**
Only if you set up a transcription server. Audio stays on your computer unless you do: the [[transcription server|Transcription#use-your-own-transcription-server]] is off until you choose it. The other features that send your content online (GitLab sharing, calendar sync, a remote LLM or [[Agent Chat]]) send text, not audio, and Chat itself never sends audio. See [[Privacy]].

**Do I need to install anything else?**
No. whisper.cpp ships inside the app. The first time you transcribe, it downloads a speech model once (about 550 MB). Power users can plug in their own GPU engine (voxtype or a whisper.cpp build).

**Do I need an internet connection?**
To download the app and the speech model once, and for online features such as [[Agent Chat]] or a transcription server you set up. Without them, recording, transcription and local summaries work fully offline. The calendar keeps each month on your device too.

**How do I update?**
Install the new version over the old one: run the one-line install again, or download it from the website. Automatic updates are off for now. See [[Updates]].

**Which calendars work?**
CalDAV (SOGo, Nextcloud, Zimbra, Kerio…), Microsoft 365 (Graph) and on-premises Exchange (EWS). See [[Calendar Integration]].

**Which speech model should I use?**
Start with `large-v3-turbo`. For the best accuracy, use `parakeet-tdt-0.6b-v3` (S tier; on Linux it needs voxtype's ONNX variant). See [[Transcription#speech-models]].

**Can it record Zoom, Meet or Teams calls?**
Yes. Choose **Mic + Device** and wear headphones. See [[Recording a Meeting]].

**What happens if transcription fails?**
Nothing bad. The recording is never changed by transcription. You'll see *"Your original recording is still safe."* and a **Retry** button.

**Is it really free?**
Yes. It's open source under the MIT license. No tiers, no trial, no account with us. [[Agent Chat]] is optional and uses your own Claude account, with its costs and limits.

**Can I chat with an AI in the app?**
Yes, with your own Claude Code, in versions newer than 0.2.0. It only chats: it cannot see your meetings or touch your files. See [[Agent Chat]].

**Can I use it on my phone?**
No. Local Transcriber is a desktop app for Windows and Linux (macOS is not supported). The website works on phones, so you can read about the app and find the download link there.
