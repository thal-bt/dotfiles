#!/usr/bin/env bash
# Installs these dotfiles. Idempotent: safe to run repeatedly.
# Called automatically by VS Code / Dev Containers after the dotfiles
# repository is cloned to ~/dotfiles (see README.md).

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
BASHRC="$HOME/.bashrc"

log() { printf '[dotfiles] %s\n' "$*"; }

# 1. Git configuration
ln -sfn "$DOTFILES_DIR/git/gitconfig" "$HOME/.gitconfig"
log "linked ~/.gitconfig -> $DOTFILES_DIR/git/gitconfig"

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
