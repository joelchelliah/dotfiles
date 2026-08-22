# 🚀 Dotfiles

Mac setup: shell, git, terminal, packages and system defaults.

## Setup on a new Mac

Update macOS first (**System Settings** → **General** → **Software Update**), then:

```bash
git clone git@github.com:joelchelliah/dotfiles.git ~/src/dotfiles
cd ~/src/dotfiles
./install.sh
```

That's it. The script is idempotent — re-run it any time.

> On a truly fresh Mac the first run installs the Xcode command line tools and
> exits. Run it again once that finishes.

### Partial runs

```bash
./install.sh --links    # just re-link dotfiles
./install.sh --brew     # just sync Homebrew packages
./install.sh --macos    # just apply system defaults
```

## Migrating a machine from the old setup

On a machine still using the old layout — where zsh config came from the
separate `oh-my-zsh-custom` repo cloned into `~/.oh-my-zsh/custom`:

```bash
cd ~/src/dotfiles
git pull
./migrate-from-old-setup.sh
```

It backs up the old clone (warning first if it has uncommitted or unpushed
work), removes the stale symlinks, moves any `secret.zsh` into
`~/.zshrc.local`, then runs `install.sh`.

Nothing is deleted — everything lands in `~/dotfiles-migration-backup-<date>/`.

## What's in here

| Path | Links to | What it is |
|---|---|---|
| `zsh/zshrc` | `~/.zshrc` | Shell config |
| `zsh/p10k.zsh` | `~/.p10k.zsh` | Prompt theme |
| `zsh/custom/` | `$ZSH_CUSTOM` | Aliases, functions, completions |
| `git/gitconfig` | `~/.gitconfig` | Git config and aliases |
| `ghostty/config` | `~/.config/ghostty/config` | Terminal |
| `mise/config.toml` | `~/.config/mise/config.toml` | Language runtime versions |
| `Brewfile` | — | Every package and app |
| `macos/defaults.sh` | — | System preferences |
| `lib/link.sh` | — | Symlink helper used by `install.sh` |

## Machine-local config

Two optional files stay **outside** the repo, for anything machine-specific or
secret. `install.sh` creates them if missing.

| File | For |
|---|---|
| `~/.zshrc.local` | Tokens, work paths, per-machine tweaks |
| `~/.gitconfig.local` | Per-machine git overrides (e.g. a different email) |

Both are loaded last, so they override anything in the committed configs.

## Tooling notes

### Runtimes — `mise`

Replaces nvm, rbenv and pyenv. Reads `.nvmrc`, `.python-version` and
`.mise.toml`, and switches automatically on `cd`.

```bash
mise use -g node@22    # set the global default
mise use node@20       # pin for this project (writes .mise.toml)
mise ls                # what's installed
mise current           # what's active here
mise shell java@17     # temporary, this shell only
```

Global versions live in `mise/config.toml` and are committed.

### Packages — `Brewfile`

```bash
brew bundle --file=Brewfile           # install everything listed
brew bundle cleanup --file=Brewfile   # list installed-but-unlisted packages
```

Add `--force` to `cleanup` to actually remove them.

### Shell

Oh My Zsh with Powerlevel10k. `ZSH_CUSTOM` points at `zsh/custom/` in this repo,
so `~/.oh-my-zsh` stays a plain upstream checkout that `omz update` can manage.

The theme and plugins come from Homebrew, not vendored copies.

### Modern CLI

`ls`/`ll`/`la`/`lt` → **eza** · `cat` → **bat** · `lg` → **lazygit** ·
`z`/`zi` → **zoxide**

`rg` (ripgrep) and `fd` are installed but **not** aliased over `grep`/`find` —
different flags, so shadowing them breaks scripts. The real tools are always
reachable as `command ls`, `\cat`, `/bin/cat`.

### Git diffs

**difftastic** is the default for `git diff` (structural, syntax-aware).
`git dd` gives a conventional line diff through **delta** when that reads better.

## Manual steps

Things `install.sh` can't do:

- **App Store apps** — Xcode and anything else bought there
- **Xcode license** — `sudo xcodebuild -license`
- **1Password** — sign in
- **Terminal font** — already set in `ghostty/config`; nothing to do. The
  Brewfile installs the font, and the config selects it by exact family name.
  If glyphs render as boxes, check the name matches:
  `ghostty +list-fonts | grep -i fira`
- **SSH keys** — `gh auth login` handles GitHub; other hosts are manual
