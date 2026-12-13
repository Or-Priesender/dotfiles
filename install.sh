#!/bin/bash
# New Mac: bash -c "$(curl -fsSL https://raw.githubusercontent.com/Or-Priesender/dotfiles/main/install.sh)"
# Safe to run again on an existing machine.
set -euo pipefail

DOTFILES_DIR="$HOME/dotfiles"
REPO_URL="https://github.com/Or-Priesender/dotfiles.git"
PACKAGES=(zsh git tmux ghostty nvim sketchybar k9s claude rex)
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

if [ ! -x /opt/homebrew/bin/brew ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

if [ ! -d "$DOTFILES_DIR/.git" ]; then
    git clone --recurse-submodules "$REPO_URL" "$DOTFILES_DIR"
fi
git -C "$DOTFILES_DIR" submodule update --init --recursive

# Some casks or App Store apps can fail; do not stop the rest of the setup.
brew bundle install --file="$DOTFILES_DIR/Brewfile" || echo "WARNING: some Brewfile entries failed, check the output above."
# Work Mac only: DOTFILES_WORK=1 also installs Brewfile.work.
if [ "${DOTFILES_WORK:-0}" = "1" ]; then
    brew bundle install --file="$DOTFILES_DIR/Brewfile.work" || echo "WARNING: some Brewfile.work entries failed, check the output above."
fi

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
for plugin in tom-auger/cmdtime zsh-users/zsh-autosuggestions; do
    [ -d "$ZSH_CUSTOM/plugins/${plugin#*/}" ] || git clone --depth 1 "https://github.com/$plugin" "$ZSH_CUSTOM/plugins/${plugin#*/}"
done

# Stow does not overwrite real files, so move them out of the way first.
mkdir -p "$HOME/.config"
for pkg in "${PACKAGES[@]}"; do
    for src in "$DOTFILES_DIR/$pkg"/.[!.]* "$DOTFILES_DIR/$pkg"/.config/* "$DOTFILES_DIR/$pkg"/.claude/*; do
        [ -e "$src" ] || continue
        case "$(basename "$src")" in .config|.claude) continue ;; esac
        target="$HOME/${src#"$DOTFILES_DIR/$pkg/"}"
        if [ -e "$target" ] && [ ! -L "$target" ]; then
            mkdir -p "$BACKUP_DIR"
            mv "$target" "$BACKUP_DIR/"
            echo "Moved existing $target to $BACKUP_DIR"
        fi
    done
done
stow --dir="$DOTFILES_DIR" --target="$HOME" --restow "${PACKAGES[@]}"

TPM_DIR="$HOME/.config/tmux/plugins/tpm"
[ -d "$TPM_DIR" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
"$TPM_DIR/bin/install_plugins" || echo "WARNING: tmux plugins did not install, run prefix + I in tmux."

if [ ! -f "$HOME/.secrets" ]; then
    cp "$DOTFILES_DIR/.secrets.template" "$HOME/.secrets"
    chmod 600 "$HOME/.secrets"
    echo "Created ~/.secrets from template. Add your real values."
fi

echo
echo "Done. Next steps:"
echo "  1. Fill in ~/.secrets"
echo "  2. Set your git email in ~/.gitconfig.local: git config --file ~/.gitconfig.local user.email <email>"
echo "     Work Mac: also copy ~/.torq.zsh ~/.gcloud-aliases ~/.scripts/ from the old Mac"
echo "  3. Run 'exec zsh'"
echo "  4. In Claude Code: /plugin marketplace add Or-Priesender/tmux-agent-status"
echo "     then /plugin install tmux-agent-status@tmux-agent-status"
