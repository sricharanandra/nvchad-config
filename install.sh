#!/usr/bin/env bash
# Install the nvim-lean config locally (idempotent). Arch-focused dependency hints.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim-lean"
BIN="$HOME/.local/bin"

echo "== Linking config =="
if [ -e "$CFG" ] || [ -L "$CFG" ]; then
    if [ "$(readlink -f "$CFG" 2>/dev/null || true)" = "$REPO" ]; then
        echo "  already linked: $CFG -> $REPO"
    else
        echo "  warning: $CFG already exists and is not this repo; leaving it alone"
    fi
else
    ln -s "$REPO" "$CFG"
    echo "  linked: $CFG -> $REPO"
fi

echo "== Linking updater =="
mkdir -p "$BIN"
ln -sfn "$REPO/bin/nvim-lean-update" "$BIN/nvim-lean-update"
chmod +x "$REPO/bin/nvim-lean-update"
echo "  linked: $BIN/nvim-lean-update"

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
    # dedupe (base-devel listed for both cc and make)
    uniq=($(printf '%s\n' "${missing[@]}" | sort -u))
    echo "  missing: ${uniq[*]}"
    echo "  install with:  sudo pacman -S --needed ${uniq[*]}"
else
    echo "  all present"
fi

cat <<'EOF'

== Done ==
Add this to your shell rc (e.g. ~/.bashrc or ~/.zshrc):

    alias vl='NVIM_APPNAME=nvim-lean nvim'

Then start it once; it installs plugins, Mason tools and treesitter parsers
in the background on first launch:

    vl

To pin plugins to the tested versions first:
    NVIM_APPNAME=nvim-lean nvim --headless "+Lazy! restore" +qa
EOF
