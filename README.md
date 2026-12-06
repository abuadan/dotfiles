# ☕️ Dotfiles ☕️

Heavily inspired by the wonderful [nyx](https://github.com/EdenEast/nyx.git) repo, please check it out.

## Installation

There are several bash scripts used for Installation, the structure of the project means that most of the heavy lifting is done
via symlinking. Each `config/.config/*` entry is symlinked into `~/.config/` individually (not the whole folder at once), so
apps that write their own cache/state into `~/.config/<app>` don't end up writing into this repo's working tree. Anything
already on disk that would be replaced by a symlink is backed up first (see `setup/utils/backup.sh`), not overwritten blindly.

### Running it

```shell
git clone git@github.com:abuadan/dotfiles.git ~/Github/dotfiles
~/Github/dotfiles/install.sh            # add --with-extras for gcloud and fzf-git
```

`install.sh` initialises the submodules (`config/.config/nvim`, `config/.config/tmux/oh-my-tmux`),
links the shell profiles into `$HOME`, links each `config/.config/*` entry into `~/.config/`, links
`bin/` to `$XDG_DATA_HOME/sbin`, and on macOS installs the Brewfile. A step marked critical that
fails stops the install.

### Per-machine settings

The repo is shared between machines with different usernames, so nothing in it may hard-code a home
path: use `$HOME`/`$XDG_*` in scripts and relative paths for symlinks.

Anything machine-specific lives outside the repo and is picked up if present:

| File | Used for |
|:-----|:---------|
| `~/.local/share/git/config` | git name, email and commit signing (template: `config/.config/git/local.conf.example`, GPG and 1Password variants) |
| `~/.local/share/zsh/{zshenv,zprofile,zshrc}` | extra zsh settings for this machine only |
| `~/.local/bin` | scripts that shouldn't be in the repo (on `PATH`) |

`install.sh` warns at the end if no git email is configured.

### Layout

```shell
setup
├── macos
│   ├── brew              # installs Homebrew + Brewfile
│   ├── settings          # macOS defaults
│   └── utils/Brewfile
├── packages              # rust.sh, fzf-git.sh, gcloud.sh
├── terminal/terminfo.sh
└── utils                 # backup.sh, dotfiles_home.sh, pretty_echo.sh
config
├── .zshenv .profile .bashrc .bash_profile   # linked into $HOME
└── .config               # each entry linked into ~/.config (zsh reads ~/.config/zsh via ZDOTDIR)
bin                       # linked to $XDG_DATA_HOME/sbin
```

### Checks

`make lint` runs `bash -n`/`zsh -n` and shellcheck (warnings for install/setup scripts, errors elsewhere).
CI runs it on Linux and macOS.
