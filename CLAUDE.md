# Dotfiles monorepo

Personal dotfiles for macOS (primary) and Linux, shared across machines with different usernames.
Mostly symlink-driven: `install.sh` links `config/.config/*` entries individually into `~/.config/`,
`config/.*` into `$HOME`, and `bin/` to `$XDG_DATA_HOME/sbin`. Editing a file here edits the live config.
See `README.md` for layout and install details, `KEYBINDINGS.md` for keybinds.

## Commands

- `./install.sh [--with-extras|--with-gcloud|--with-fzf-git]` – bootstrap (inits submodules, symlinks, Brewfile on macOS).
- `./update.sh` – fetch and fast-forward each submodule to its remote default branch (`main` for nvim, `master` for oh-my-tmux). Doesn't commit the moved pointers.
- `make lint` – `bash -n`/`zsh -n` plus shellcheck. CI runs it on Linux and macOS. New scripts must be added to `BASH_FILES`/`STRICT_FILES` in the `Makefile`.

## Submodules

- `config/.config/nvim` (abuadan/nvim) – has its own branches and history; check which branch it is on before touching it.
- `config/.config/tmux/oh-my-tmux` (gpakosz/.tmux). `tmux/tmux.conf` is a relative symlink into it, so if the submodule is empty
  tmux silently loads no config and all keybindings vanish. Fix: `git submodule update --init`. Customisations live in `tmux/tmux.conf.local`.
- Network operations (submodule fetches, installs) are for the user to run, not Claude.

## Shell environment quirks (important when running commands)

- `cat` is aliased to `bat` (`config/.config/shell/sh/004-aliases.sh`), so it adds line numbers, borders and ANSI colour.
  Never use `cat` to write files or pipe content (a heredoc via `cat > file` corrupts the file with decorations).
  Use the Write/Read tools, or `ccat` (alias for `command cat`) when plain output is genuinely needed.
  `plainbat` is `bat --style=plain --color=never --wrap=never`, for capturing bat output in `$(...)`.
- `lls` is the real, unaliased `ls`. `ls` itself is `eza` with icons and colour; `grep` is `grep --color=auto`; `tmux` is `tmux -u`.
- On macOS, `sed` etc. are GNU versions via the zim prezto `gnu-utility` module (`gsed`). BSD `sed -i ''` syntax breaks; use `-i` alone, or prefer the Edit tool.
- Every interactive shell prints a zoxide "possible configuration issue" warning. Ignore it; it is noise in command output.
- Shell config is split by number prefix under `config/.config/shell/{sh,bash,zsh,login}`; `sh/` is shared by bash and zsh, so keep it POSIX-ish
  and guard macOS/Linux differences (e.g. `df` flags are GNU-only).

## Conventions

- Never hard-code a home path or username: use `$HOME`/`$XDG_*` and relative symlinks.
- Machine-specific settings live outside the repo (`~/.local/share/git/config`, `~/.local/share/zsh/*`, `~/.local/bin`). Never commit these or any credentials.
- `install.sh` distinguishes `critical` steps (abort on failure) from `optional` ones (warn); keep that split for new steps.
- Scripts use helpers from `setup/utils/pretty_echo.sh` (`info`, `warning`, `error`; `error` exits).
- Anything replacing an existing file on disk goes through `setup/utils/backup.sh` first.
