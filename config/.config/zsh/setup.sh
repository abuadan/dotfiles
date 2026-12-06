#!/usr/bin/env bash

# Setup all zsh dependencies to ensure that can run it

DOTFILES="$(cd -- "$(dirname "$0")/../../.." && pwd -P)"

echo "Dotfiles directory; $DOTFILES"

. "$DOTFILES/setup/utils/backup.sh" --source-only

echo "Linking profile files"
for f in .bash_profile .bashrc .profile .zshenv; do
	backup "$HOME/$f"
	ln -sf "$DOTFILES/config/$f" "$HOME/$f"
done

# The zsh files themselves (.zshrc, .zprofile, .zlogout) are not linked into $HOME:
# ~/.zshenv sets ZDOTDIR=~/.config/zsh, so zsh reads them from there.

echo "Settings up TPM for TMUX"
# Clone into the repo, not ~/.config/tmux: install.sh later replaces ~/.config/tmux with a
# symlink to the repo, and a real directory there would be moved into the backup with tpm in it.
TPM_DIR="$DOTFILES/config/.config/tmux/plugins/tpm"
if ! [[ -d "$TPM_DIR" ]]; then
	echo "Cloning tpm"
	git clone https://github.com/tmux-plugins/tpm "$TPM_DIR" || exit 1
else
	echo "TPM already installed"
fi
