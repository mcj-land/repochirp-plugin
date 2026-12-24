#!/bin/sh
# Installs agentctl and adds the repochirp plugin to the coding agents it finds.
# It writes to your home folder only, and never uses sudo.
set -eu

# In a function, so that half a download does nothing.
main() {
repo=mcj-land/repochirp-plugin
plugin=${REPOCHIRP_PLUGIN:-$repo}
from=${REPOCHIRP_DOWNLOAD:-https://github.com/$repo/releases/latest/download}

say() { printf '%s\n' "$*"; }
fail() { say "repochirp: $*" >&2; exit 1; }

case "$(uname -s) $(uname -m)" in
  "Darwin arm64") build=macos-arm64 ;;
  "Linux x86_64") build=linux-x64 ;;
  "Linux aarch64" | "Linux arm64") build=linux-arm64 ;;
  *) fail "there is no download for $(uname -s) $(uname -m) yet" ;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$from/agentctl-$build.tar.gz" -o "$tmp/agentctl-$build.tar.gz" || fail "could not download agentctl"
curl -fsSL "$from/checksums.txt" -o "$tmp/checksums.txt" || fail "could not download the checksums"
if command -v sha256sum >/dev/null 2>&1; then sum=$(sha256sum "$tmp/agentctl-$build.tar.gz"); else sum=$(shasum -a 256 "$tmp/agentctl-$build.tar.gz"); fi
grep -qx "${sum%% *}  agentctl-$build.tar.gz" "$tmp/checksums.txt" || fail "the download is damaged; try again"
tar -xzf "$tmp/agentctl-$build.tar.gz" -C "$tmp"

# Replace an earlier copy where it is; otherwise use a folder of yours.
old=$(command -v agentctl || true)
bin=${REPOCHIRP_BIN:-}
if [ -z "$bin" ]; then
  bin=$HOME/.local/bin
  case "$old" in "$HOME"/*) bin=$(dirname "$old") ;; esac
fi
mkdir -p "$bin"
running=
if [ -n "$old" ] && "$old" stop >/dev/null 2>&1; then running=1; fi
cp "$tmp/agentctl" "$bin/.agentctl.new"
chmod 755 "$bin/.agentctl.new"
mv -f "$bin/.agentctl.new" "$bin/agentctl"
[ -z "$running" ] || "$bin/agentctl" start >/dev/null 2>&1 || true
say "Installed agentctl in $bin"

added=
add() { # name, then its commands' result
  if [ "$2" = 0 ]; then added=1; say "Added the plugin to $1"; else say "Could not add the plugin to $1. See https://github.com/$repo"; fi
}
if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add "$plugin" >/dev/null 2>&1 </dev/null || claude plugin marketplace update repochirp >/dev/null 2>&1 </dev/null || true
  r=0; claude plugin install repochirp@repochirp >/dev/null 2>&1 </dev/null || r=1; add "Claude Code" $r
fi
if command -v codex >/dev/null 2>&1; then
  codex plugin marketplace add "$plugin" >/dev/null 2>&1 </dev/null || true
  r=0; codex plugin add repochirp@repochirp >/dev/null 2>&1 </dev/null || r=1; add "Codex. Type /hooks in it and approve repochirp" $r
fi
if command -v agy >/dev/null 2>&1; then
  r=0; agy plugin install "$tmp/plugins/antigravity" >/dev/null 2>&1 </dev/null || r=1; add "Antigravity" $r
fi
if [ -d "$HOME/.cursor" ]; then
  mkdir -p "$HOME/.cursor/plugins/local"
  rm -rf "$HOME/.cursor/plugins/local/repochirp"
  r=0; cp -R "$tmp/plugins/grok-build" "$HOME/.cursor/plugins/local/repochirp" || r=1; add "Grok Build. Reload its window" $r
fi

case ":$PATH:" in
  *":$bin:"*) ;;
  *) say ""; say "Your terminal does not look in $bin yet. Add this line to ~/.zshrc or ~/.bashrc and open a new terminal:"; say "  export PATH=\"$bin:\$PATH\"" ;;
esac
say ""
if [ -n "$added" ]; then say "Next, in your project's folder:  agentctl setup"
else say "No agent was found here. In your project's folder, this sets them up without the plugin:  agentctl setup --no-plugin"; fi
}

main
