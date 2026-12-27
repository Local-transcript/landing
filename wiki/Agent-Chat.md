# Agent Chat

**Chat** lets you write to your own Claude Code from inside Local Transcriber. It is off until you connect it, and it answers you, and, with look changes on, can change how the app looks. It does not see your meetings.

> Chat needs a version of the app (or of the core packages) that has it. Versions up to 0.2.0 do not.

## What you need

- The desktop app, or the `ltc` command line. Chat does not work in a browser or in the [[Server Edition]].
- [Claude Code](https://code.claude.com/docs/en/setup) installed on the same computer.
- Your own Claude account, signed in: run `claude` in a terminal and sign in. Your account's usage limits and costs apply.

Signing in with an API key, another server or a cloud provider is not supported.

## In the app

| To | Do this |
| --- | --- |
| **Open Chat** | Click **Chat** in the top bar. **Esc** or **×** closes it. |
| **Connect** | Read where your messages go, then click **Connect Claude Code**. |
| **Write** | Type and press **Enter** or **Send**. **Shift+Enter** starts a new line. |
| **Stop a reply** | Click **■ Stop**. The text received so far stays. |
| **Start a new chat** | Click **New chat**. |
| **Open an earlier chat** | Click **Chats** and pick one. |
| **Delete a chat** | Click **Chats**, then **Delete** next to it, then **Delete chat**. |
| **Disconnect** | Click **Disconnect**. A running reply stops and your chats stay. The app shows them again after you connect, or right away while [[Chat is refused|Agent-Chat#when-chat-is-refused]]. `ltc agent chats` lists them at any time. |

Replies are shown as plain text. One reply is written at a time.

If Claude Code is missing or cannot be used, the panel says why. Fix it, then click **Check again**.

If the app says the background part is from an older version, click **Restart background part**.

## With `ltc`

The same chats, from a terminal. In the desktop app's own copy, write `local-transcribe --cli` instead of `ltc` (see [[Command Line]]).

```sh
ltc agent status                              # is Claude Code found and connected? sends nothing
ltc agent connect                             # read the "notice" it prints: where messages go
ltc agent send --text "Draft a short agenda"  # a new chat; prints its chatId
ltc agent send --chat-id <id> --text "Shorter, please"
ltc agent chat --chat-id <id>                 # read the chat, with the reply received so far
ltc agent chats                               # all chats, latest first
ltc agent stop --chat-id <id>                 # stop the running reply
ltc agent delete --chat-id <id>
ltc agent disconnect
```

`send` returns at once, before the reply is written. Run `ltc agent chat` to read it. Text typed in a command can stay in your terminal's history.

## What the agent can and cannot do

It can answer questions, explain, and draft or rewrite text you give it.

In the app, clicking **Connect** also allows **look changes**; the Connect notice says so. (If you connected before that notice mentioned them, Chat asks once instead: **Allow look changes** or **No**. If you switched them off, they stay off until you switch them on.) You can switch them on or off any time in **Settings → Chat → Look changes → Let Claude Code change the look**. Switched on, Claude Code can change colours, corners, fonts and similar, and you can undo each change. Switched off, your saved looks and the look you have now stay as they are.

It cannot:

- run commands, or read or change files,
- see your meetings, recordings, transcripts, summaries or settings (paste the text you want help with),
- use the web,
- start recordings, or read your calendar.

If a reply tries to use anything other than text, such as a web search, it is stopped and marked as failed. This acts after Claude Code reports it, so it does not prove that nothing was sent.

## Where your messages go

- Each message you send goes to **Anthropic** (`api.anthropic.com`) through your own Claude account. Nothing goes until you send.
- With **Look changes** on, the current look and the names of your saved looks are sent along with your messages.
- Claude Code adds basic details, such as the chat folder's full path (it normally contains your computer user name), the system version, the date, a device id and a note identifying your account.
- If a company manages Claude Code, its rules still apply and it can see your messages.
- Chats are stored on your computer. Claude Code keeps its own copy too; deleting a chat removes that copy where possible, and tells you if it could not. What Anthropic keeps is up to your Claude account's terms.

### The network log

Each message is noted in the network log: the time, the destination and why, not the text. If it cannot be noted, it is not sent.

- In the app: **Settings → Storage & privacy → Network activity**.
- In a terminal: `ltc settings get network-log`.

### Behind a proxy

Claude Code gets the usual proxy settings (`HTTP_PROXY`, `HTTPS_PROXY`, `ALL_PROXY`, `NO_PROXY`) and certificate settings (`SSL_CERT_FILE`, `SSL_CERT_DIR`, `NODE_EXTRA_CA_CERTS`) that the app's background service was started with. If you change them, restart the service (`ltc stop`, then start it again where they are set).

A proxy your traffic goes through, for example a company one, can also read your messages.

## When Chat is refused

Claude Code can apply an `env` block (a list of settings) from some of its own files to every run. That could add web search or send your messages somewhere else. While such a block is there and not empty, you cannot connect or send. The same happens when one of these files cannot be read or understood. The message names the file.

You can still read, delete and disconnect. There is no "continue anyway".

**Personal settings** (yours to change):

| File | What to do |
| --- | --- |
| `~/.claude.json`, `~/.claude/.config.json`, or `.claude.json` / `.config.json` in your `CLAUDE_CONFIG_DIR` folder | Empty or remove `env` in the named file, or repair the file. Then click **Check again**. |

**Company settings** (ask whoever manages Claude Code on your computer):

| File | What to do |
| --- | --- |
| `managed-settings.json` or `managed-settings.d/` in `/etc/claude-code` (Linux) or `C:\Program Files\ClaudeCode` (Windows), and `remote-settings.json` or `state/hybrid-settings.json` in your Claude folders | Send them the message Chat shows. Do not edit these yourself. |

If the message says `HOME` or `CLAUDE_CONFIG_DIR` is not a full path, correct it and restart the background service (`ltc stop`).

## Other messages

| Message | What to do |
| --- | --- |
| Claude Code was not found on this computer | [Install it](https://code.claude.com/docs/en/setup), sign in, then **Check again**. |
| This version of Claude Code cannot be restricted to chat only | Update Claude Code. |
| Claude Code was found but did not answer a version check | Reinstall or update Claude Code. |
| Claude Code is not signed in | Run `claude` in a terminal and sign in. |
| Your Claude usage limit is reached | Try again later. |
| Claude Code no longer has this conversation | Start a new chat. |
| The agent is busy with another reply | Wait, or stop that reply. |
| It is unclear whether your message was sent | Look at the chat before you send it again. |

## Known limits

- Claude Code is the only agent you can connect.
- Text only: no files, pictures or meetings can be attached.
- One reply at a time.
- If the background service stops during a reply, the reply is kept as stopped. If it is killed by force, about the last second of text can be lost, and Claude Code may keep running until you end it.
- The check for `env` blocks reads the files listed above. It does not cover rules supplied by a company helper program, rules Anthropic's server sends when Claude Code starts, or rules set in the Windows registry. On Windows with WSL, it does not read the Windows rules from inside WSL.
