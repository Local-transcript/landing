#!/bin/sh
# Local Transcriber installer for Linux.
#
#   curl -fsSL https://transcript.sierock.com/install.sh | sh
#   curl -fsSL https://transcript.sierock.com/install.sh | sh -s -- --deb
#
# Downloads the newest release from GitHub (and nothing else), checks it
# against the release's SHA256SUMS.txt, then installs it:
#   (default)  the AppImage → ~/.local/bin/local-transcribe, plus a menu entry. No sudo.
#              Also makes the ltc command: ~/.local/bin/ltc, a small launcher for the
#              command line inside the app. An ltc you already have is left alone.
#              Remove it by hand (only if it is ours):
#              grep -q '^# local-transcriber-ltc-launcher (made by install.sh' ~/.local/bin/ltc && rm ~/.local/bin/ltc
#   --deb      the .deb with apt (sudo); includes ltc
#   --rpm      the .rpm with dnf / zypper (sudo); includes ltc
#   --core     only the background service + command line (ltcd, ltc),
#              no desktop app → ~/.local/lib/local-transcript-core, ~/.local/bin
#   --version X.Y.Z   a specific version instead of the newest
#   --download-only   download and verify, print the file, install nothing
#
# Read it before you run it: https://github.com/Local-transcript/landing/blob/main/install.sh
set -eu

UI_REPO="Local-transcript/ui"
CORE_REPO="Local-transcript/core"
API="https://api.github.com/repos"
DL="https://github.com"

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'USAGE'
Local Transcriber installer for Linux.
  curl -fsSL https://transcript.sierock.com/install.sh | sh                  AppImage + ltc → ~/.local/bin (no sudo)
  curl -fsSL https://transcript.sierock.com/install.sh | sh -s -- --deb      .deb with apt (sudo)
  ... | sh -s -- --rpm             .rpm with dnf / zypper (sudo)
  ... | sh -s -- --core            only ltcd + ltc (no desktop app), no sudo
  ... | sh -s -- --version 0.2.0   a specific version
  ... | sh -s -- --download-only   download + verify, install nothing
Every download is checked against the release's SHA256SUMS.txt.
USAGE
}

kind=appimage
version=
download_only=0
while [ $# -gt 0 ]; do
  case "$1" in
    --appimage) kind=appimage ;;
    --deb) kind=deb ;;
    --rpm) kind=rpm ;;
    --core) kind=core ;;
    --version) [ $# -ge 2 ] || die "--version needs a value, e.g. --version 0.2.0"; version="${2#v}"; shift ;;
    --version=*) version="${1#--version=}"; version="${version#v}" ;;
    --download-only) download_only=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
  shift
done

# --- system -------------------------------------------------------------
case "$(uname -s)" in
  Linux) ;;
  Darwin) die "macOS is not supported. Local Transcriber runs on Windows and Linux." ;;
  *) die "unsupported system: $(uname -s). On Windows run in PowerShell: irm https://transcript.sierock.com/install.ps1 | iex" ;;
esac
case "$(uname -m)" in
  x86_64|amd64) arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) die "unsupported CPU: $(uname -m). Builds exist for x86_64 and arm64." ;;
esac

command -v curl >/dev/null 2>&1 || die "curl is required"
if command -v sha256sum >/dev/null 2>&1; then sha() { sha256sum "$1" | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
else die "sha256sum is required to verify the download"; fi

# --- which release -------------------------------------------------------
# The desktop app is released per platform: v<ver>-ubuntu carries the Linux
# files. The core is released as plain v<ver>. Drafts are never visible here.
newest_tag() { # $1 repo, $2 tag pattern (grep -E)
  curl -fsSL -H 'Accept: application/vnd.github+json' "$API/$1/releases?per_page=50" \
    | grep -o '"tag_name": *"[^"]*"' | sed 's/.*"\([^"]*\)"$/\1/' \
    | grep -E "$2" | head -n 1
}

if [ "$kind" = core ]; then
  repo=$CORE_REPO
  if [ -n "$version" ]; then tag="v$version"
  else tag=$(newest_tag "$repo" '^v[0-9]+\.[0-9]+\.[0-9]+$') || true; fi
  [ -n "${tag:-}" ] || die "no release of the core-only package yet. Install the desktop app (it includes ltc), or build the core: https://github.com/$CORE_REPO"
  ver=${tag#v}
  file="local-transcript-core-$ver-linux-$arch.tar.gz"
else
  repo=$UI_REPO
  if [ -n "$version" ]; then tag="v$version-ubuntu"
  else tag=$(newest_tag "$repo" '^v[0-9]+\.[0-9]+\.[0-9]+-ubuntu$') || true; fi
  [ -n "${tag:-}" ] || die "couldn't find a Linux release on GitHub. See $DL/$UI_REPO/releases"
  ver=${tag#v}; ver=${ver%-ubuntu}
  case "$kind" in
    appimage) file="LocalTranscriber_${ver}_linux_${arch}.AppImage" ;;
    deb) file="LocalTranscriber_${ver}_linux_${arch}.deb" ;;
    rpm) file="LocalTranscriber_${ver}_linux_${arch}.rpm" ;;
  esac
fi

# --- download + verify ---------------------------------------------------
tmp=$(mktemp -d "${TMPDIR:-/tmp}/local-transcriber.XXXXXX")
ltc_new=
cleanup() { [ -z "$ltc_new" ] || rm -f "$ltc_new"; [ "$download_only" = 1 ] || rm -rf "$tmp"; }
trap cleanup EXIT INT TERM

say "Local Transcriber $ver · $file"
curl -fL --progress-bar -o "$tmp/$file" "$DL/$repo/releases/download/$tag/$file" \
  || die "download failed: $DL/$repo/releases/download/$tag/$file"
curl -fsSL -o "$tmp/SHA256SUMS.txt" "$DL/$repo/releases/download/$tag/SHA256SUMS.txt" \
  || die "couldn't download SHA256SUMS.txt for $tag"
want=$(awk -v f="$file" '{ n = $2; sub(/^\*/, "", n) } n == f { print $1; exit }' "$tmp/SHA256SUMS.txt")
[ -n "$want" ] || die "$file is not listed in SHA256SUMS.txt"
got=$(sha "$tmp/$file")
[ "$want" = "$got" ] || die "checksum mismatch for $file (expected $want, got $got). Nothing was installed."
say "[x] SHA-256 verified"

if [ "$download_only" = 1 ]; then
  say "Downloaded to $tmp/$file (not installed)"
  exit 0
fi

as_root() { if [ "$(id -u)" = 0 ]; then "$@"; elif command -v sudo >/dev/null 2>&1; then sudo "$@"; else die "this needs root: run it as root or install sudo"; fi; }
bindir="$HOME/.local/bin"
on_path() { case ":$PATH:" in *":$bindir:"*) ;; *) say "Note: $bindir is not on your PATH. Add it, then log out and back in. For example: echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.profile" ;; esac; }

# --- the ltc command (AppImage) ------------------------------------------
# The AppImage holds ltc but puts nothing on the PATH: ~/.local/bin/ltc hands
# everything to `local-transcribe --cli`. Only a file with this exact line is ours.
ltc_marker='# local-transcriber-ltc-launcher (made by install.sh, which replaces it on every install)'

real_dir() { (CDPATH='' cd -- "$1" 2>/dev/null && pwd -P); }

# True when $bindir/ltc is ours. A link never is.
our_ltc() { [ ! -L "$bindir/ltc" ] && [ -f "$bindir/ltc" ] && grep -qxF "$ltc_marker" "$bindir/ltc" 2>/dev/null; }

# Sets $other to a runnable ltc in another PATH folder (empty: none), and
# $first to 1 when $bindir comes before it on the PATH.
find_other_ltc() {
  other=; first=0
  own=$(real_dir "$bindir")
  rest="$PATH:"
  while [ -n "$rest" ]; do
    dir=${rest%%:*}; rest=${rest#*:}
    [ -n "$dir" ] || dir=.
    if [ "$(real_dir "$dir")" = "$own" ]; then first=1
    elif [ -f "$dir/ltc" ] && [ -x "$dir/ltc" ]; then other="$dir/ltc"; return
    fi
  done
}

# Written next to its final place, then renamed: never a half-written launcher.
make_ltc() {
  quoted=$(say "$bindir" | sed "s/'/'\\\\''/g")
  ltc_new="$bindir/.ltc.new.$$"
  {
    cat <<EOF
#!/bin/sh
$ltc_marker
bin='$quoted'
EOF
    cat <<'EOF'
if [ ! -f "$bin/local-transcribe" ] || [ ! -x "$bin/local-transcribe" ]; then
  printf '%s\n' "ltc: Local Transcriber is not at $bin/local-transcribe. Reinstall it: curl -fsSL https://transcript.sierock.com/install.sh | sh   (or remove this launcher: $bin/ltc)" >&2
  exit 127
fi
exec "$bin/local-transcribe" --cli "$@"
EOF
  } > "$ltc_new" && chmod 0755 "$ltc_new" && mv -f "$ltc_new" "$bindir/ltc"
}

# --- install -------------------------------------------------------------
case "$kind" in
  appimage)
    mkdir -p "$bindir"
    install -m 0755 "$tmp/$file" "$bindir/local-transcribe"
    apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
    mkdir -p "$apps" "$icons"
    curl -fsSL -o "$icons/local-transcribe.svg" "https://transcript.sierock.com/assets/logo.svg" 2>/dev/null || true
    cat > "$apps/local-transcribe.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Local Transcriber
Comment=Private, on-device meeting transcription
Exec=$bindir/local-transcribe
Icon=local-transcribe
Terminal=false
Categories=AudioVideo;Audio;Office;
EOF
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$apps" >/dev/null 2>&1 || true
    say "[x] Installed $bindir/local-transcribe (and a menu entry)"
    if ! { command -v ldconfig >/dev/null 2>&1 && ldconfig -p 2>/dev/null | grep -q 'libfuse\.so\.2'; } && [ ! -e /usr/lib/libfuse.so.2 ] && [ ! -e /usr/lib64/libfuse.so.2 ]; then
      say "Note: AppImages need FUSE 2 (Ubuntu/Debian: sudo apt install libfuse2t64 — or libfuse2 on older releases). Or re-run with --deb / --rpm."
    fi
    cli="local-transcribe --cli --help"
    find_other_ltc
    if our_ltc; then mine=1; else mine=0; fi
    if [ "$mine" = 0 ] && { [ -L "$bindir/ltc" ] || [ -e "$bindir/ltc" ]; }; then other="$bindir/ltc"; fi
    if [ "$mine" = 0 ] && [ -n "$other" ]; then
      say "Note: you already have another ltc: $other. It was kept, and no ltc launcher was made. Use local-transcribe --cli instead."
    elif make_ltc; then
      say "[x] Installed $bindir/ltc (command line)"
      if [ -n "$other" ]; then
        say "Note: you also have another ltc: $other. It was kept. The first folder on your PATH wins."
      fi
      if [ -z "$other" ] || [ "$first" = 1 ]; then cli="ltc --help"; fi
    else
      say "Note: couldn't write $bindir/ltc. Use local-transcribe --cli instead."
    fi
    on_path
    say "Start it from your app menu, or run: local-transcribe   (command line: $cli)"
    ;;
  deb)
    if command -v apt-get >/dev/null 2>&1; then as_root apt-get install -y "$tmp/$file"
    elif command -v dpkg >/dev/null 2>&1; then as_root dpkg -i "$tmp/$file"
    else die "no apt or dpkg here: use --rpm or the default AppImage"; fi
    say "[x] Installed. Start Local Transcriber from your app menu, or run: local-transcribe   (command line: ltc --help)"
    ;;
  rpm)
    if command -v dnf >/dev/null 2>&1; then as_root dnf install -y "$tmp/$file"
    elif command -v zypper >/dev/null 2>&1; then as_root zypper --non-interactive install --allow-unsigned-rpm "$tmp/$file"
    elif command -v rpm >/dev/null 2>&1; then as_root rpm -U "$tmp/$file"
    else die "no dnf, zypper or rpm here: use --deb or the default AppImage"; fi
    say "[x] Installed. Start Local Transcriber from your app menu, or run: local-transcribe   (command line: ltc --help)"
    ;;
  core)
    libdir="$HOME/.local/lib/local-transcript-core"
    tar -xzf "$tmp/$file" -C "$tmp"
    src="$tmp/${file%.tar.gz}"
    [ -x "$src/ltcd" ] && [ -x "$src/ltc" ] || die "unexpected package layout in $file"
    rm -rf "$libdir.new"; mkdir -p "$(dirname "$libdir")"
    cp -R "$src" "$libdir.new"
    rm -rf "$libdir"; mv "$libdir.new" "$libdir"
    mkdir -p "$bindir"
    ln -sf "$libdir/ltcd" "$bindir/ltcd"
    ln -sf "$libdir/ltc" "$bindir/ltc"
    say "[x] Installed ltcd + ltc in $libdir (linked from $bindir)"
    on_path
    say "Next: ltc service install   (start the core at login)   ·   ltc --help   ·   ltc tui"
    ;;
esac
