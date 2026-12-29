#!/usr/bin/env bash
# Bootstrap this machine's ~/.claude from the clankit repo.
# Symlinks keep the repo as source of truth: edit anywhere, commit here.
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Respects CLAUDE_CONFIG_DIR, so the kit can bootstrap alternate config stores
# (e.g. a personal ~/.claude-personal next to a work ~/.claude).
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$CLAUDE_DIR"
echo "installing into $CLAUDE_DIR"

link() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak"
    echo "backed up  $dest -> $dest.bak"
  fi
  ln -sfn "$src" "$dest"
  echo "linked     $dest -> $src"
}

link "$KIT_DIR/home/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"

# The status bar's widget layout, shared by every config store; its custom-command widgets live beside it.
mkdir -p "$HOME/.config"
link "$KIT_DIR/home/ccstatusline" "$HOME/.config/ccstatusline"

# settings.json is a bootstrap template, not a symlink — live settings accrue
# machine-specific state (granted permissions, hooks added by installed tools).
if [ ! -f "$CLAUDE_DIR/settings.json" ]; then
  cp "$KIT_DIR/home/settings.json" "$CLAUDE_DIR/settings.json"
  echo "installed  settings.json (from template)"
else
  echo "kept       settings.json (already exists; template at home/settings.json)"
fi

cat <<EOF

Done. Next, inside Claude Code:
  /plugin marketplace add mrgawrys/clankit
  /plugin install clankit-dev@clankit
  /plugin install clankit-life@clankit   # optional: personal-life skills
  /plugin install tomito@clankit         # optional: macOS + the Tomito app
  /plugin install mermaid-pane@clankit   # optional: needs mmdc; chafa inside Zellij

Only if this checkout is the clone you edit, add it as the marketplace instead.
Edits then go live on save, but it never updates from GitHub:
  /plugin marketplace add $KIT_DIR
EOF
