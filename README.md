# Dotfiles

macOS configuration, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level folder is a Stow package. Its content mirrors `$HOME`, and Stow links it into place.
The real files live in this repo, and `$HOME` has only symlinks, so edits go straight into git.

| Package | Links |
|---|---|
| `zsh` | `~/.zshrc`, `~/.zprofile`, `~/.aliases` |
| `git` | `~/.gitconfig`, `~/.gitconfig-torq`, `~/.gitattributes`, `~/.config/git` |
| `tmux` | `~/.config/tmux` |
| `ghostty` | `~/.config/ghostty` |
| `nvim` | `~/.config/nvimk` ([kickstart.nvim fork](https://github.com/Or-Priesender/kickstart.nvim), git submodule, used via `NVIM_APPNAME=nvimk`) |
| `sketchybar` | `~/.config/sketchybar` |
| `k9s` | `~/.config/k9s` |
| `rex` | `~/.config/rex` ([Rex](https://www.superlogical.com/rex) config, ported from the tmux config). Turn on **Remote control** in Rex's settings, or most key bindings, the pickers and rex-reply will not work. |
| `claude` | `~/.claude/statusline.sh`, `~/.claude/themes` (Claude Code status line and gruvbox theme). `settings.json` is not here, because it has Torq data. |

`Brewfile` lists the core Homebrew packages for every Mac. `Brewfile.work` lists the work-only packages
(Kubernetes, cloud, Go tooling, Torq tools, work apps). Neither is a Stow package.

`raycast/raycast.rayconfig` is a Raycast settings export, encrypted with the export password. It is not a Stow package.
To restore it, open it in Raycast (Settings, Advanced, Import) and enter the password.
To update it, export from Raycast and replace the file.

## Install on a new Mac

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Or-Priesender/dotfiles/main/install.sh)"

# Work Mac: also install Brewfile.work
DOTFILES_WORK=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Or-Priesender/dotfiles/main/install.sh)"
```

The script installs Homebrew, clones this repo to `~/dotfiles`, installs the Brewfile, oh-my-zsh and its plugins,
moves existing files to `~/.dotfiles-backup-<date>`, links all packages and creates `~/.secrets` from the template.
It is safe to run again.

After it finishes, fill in `~/.secrets`, set your git email in `~/.gitconfig.local`, and on a work Mac copy the Torq files
from the old Mac (see [Secrets](#secrets)).

## Daily use

```bash
# Add a new config (example: lazygit)
mkdir -p ~/dotfiles/lazygit/.config
mv ~/.config/lazygit ~/dotfiles/lazygit/.config/
stow -d ~/dotfiles -t ~ lazygit

# Update the Brewfile after installing or removing packages.
# `brew bundle dump` writes everything installed, so do not dump into Brewfile on a work Mac.
# Add the line to Brewfile (every Mac) or Brewfile.work (work only) by hand instead.
# This lists installed packages that are in neither file (dry run, removes nothing):
cat ~/dotfiles/Brewfile ~/dotfiles/Brewfile.work | brew bundle cleanup --file=-

# Remove the links of a package
stow -d ~/dotfiles -t ~ -D k9s
```

Neovim changes are committed in the submodule first, then the new submodule commit in this repo.

## Secrets

This repo is public. Secrets go in `~/.secrets` (git-ignored, sourced by `.zshrc`).
Git `user.email` is in `~/.gitconfig.local` (included by `.gitconfig`, not in this repo), so each Mac can use its own email.

Torq work config is in `~/.torq.zsh` (sourced by `.zshrc` if it exists), with `~/.gcloud-aliases` and `~/.scripts`. These are not in this repo. Copy them manually to a new machine.
