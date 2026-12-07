#!/usr/bin/env bash
# Installs these dotfiles. Idempotent: safe to run repeatedly.
# Called automatically by VS Code / Dev Containers after the dotfiles
# repository is cloned to ~/dotfiles (see README.md).

set -euo pipefail

# --root: install for the root user (uses /root instead of $HOME)
INSTALL_HOME="$HOME"
for arg in "$@"; do
    case "$arg" in
        --root) INSTALL_HOME="/root" ;;
        *)
            printf 'Unknown argument: %s\n' "$arg" >&2
            printf 'Usage: %s [--root]\n' "${BASH_SOURCE[0]}" >&2
            exit 1
            ;;
    esac
done

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$INSTALL_HOME/.local/bin"
BASHRC="$INSTALL_HOME/.bashrc"

log() { printf '[dotfiles] %s\n' "$*"; }

# 1. Git configuration
ln -sfn "$DOTFILES_DIR/git/gitconfig" "$INSTALL_HOME/.gitconfig"
log "linked $INSTALL_HOME/.gitconfig -> $DOTFILES_DIR/git/gitconfig"

# 2. CLI tools: link everything in bin/ into ~/.local/bin
mkdir -p "$BIN_DIR"
for tool in "$DOTFILES_DIR"/bin/*; do
    [ -e "$tool" ] || continue
    name="$(basename "$tool")"
    ln -sfn "$tool" "$BIN_DIR/$name"
    log "linked $BIN_DIR/$name"
done

# 3. Make sure ~/.local/bin is on PATH for interactive bash sessions.
#    Ubuntu's default ~/.profile already adds it, but devcontainer
#    images do not always ship that default.
if ! grep -qs 'dotfiles: PATH' "$BASHRC"; then
    cat >> "$BASHRC" << 'EOF'

# dotfiles: PATH
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
EOF
    log "added ~/.local/bin to PATH in ~/.bashrc"
fi

log "install finished"
