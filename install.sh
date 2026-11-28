#!/usr/bin/env bash
# Install this config as your main Neovim config (~/.config/nvim). Idempotent.
# Any existing ~/.config/nvim (e.g. your old NvChad) is backed up, never deleted.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
BIN="$HOME/.local/bin"

echo "== Linking config =="
resolved="$(readlink -f "$CFG" 2>/dev/null || true)"
if [ -n "$resolved" ] && [ "$resolved" = "$REPO" ]; then
    echo "  already installed: $CFG -> $REPO"
elif [ -e "$CFG" ] || [ -L "$CFG" ]; then
    backup="$CFG.nvchad-backup-$(date +%Y%m%d-%H%M%S)"
    mv "$CFG" "$backup"
    ln -s "$REPO" "$CFG"
    echo "  backed up old config to: $backup"
    echo "  linked: $CFG -> $REPO"
else
    ln -s "$REPO" "$CFG"
    echo "  linked: $CFG -> $REPO"
fi

echo "== Linking updater =="
mkdir -p "$BIN"
ln -sfn "$REPO/bin/nvim-update" "$BIN/nvim-update"
chmod +x "$REPO/bin/nvim-update"
echo "  linked: $BIN/nvim-update"

echo "== Checking dependencies =="
# cmd:arch-package
deps=(nvim:neovim git:git curl:curl unzip:unzip tree-sitter:tree-sitter fd:fd rg:ripgrep cc:base-devel make:base-devel)
missing=()
for entry in "${deps[@]}"; do
    cmd="${entry%%:*}"
    pkg="${entry#*:}"
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$pkg")
done
if [ ${#missing[@]} -gt 0 ]; then
    uniq=($(printf '%s\n' "${missing[@]}" | sort -u))
    echo "  missing: ${uniq[*]}"
    echo "  install with:  sudo pacman -S --needed ${uniq[*]}"
else
    echo "  all present"
fi

cat <<'EOF'

== Done ==
This config now loads with plain `nvim`. Start it once; it installs plugins,
Mason tools and treesitter parsers in the background on first launch:

    nvim

To pin plugins to the tested versions first:
    nvim --headless "+Lazy! restore" +qa
EOF
