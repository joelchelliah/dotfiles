# 🚀 Dotfiles

Mac setup: shell, git, terminal, packages and system defaults.

## Setup on a new Mac

Update macOS first (**System Settings** → **General** → **Software Update**), then:

```bash
# HTTPS, not SSH — there is no key on the machine yet. `gh auth login`
# creates one later in the run; switch the remote over afterwards with:
#   git remote set-url origin git@github.com:joelchelliah/dotfiles.git
git clone https://github.com/joelchelliah/dotfiles.git ~/src/dotfiles
cd ~/src/dotfiles
./install.sh
```

That's it. The script is idempotent — re-run it any time.

> On a truly fresh Mac, typing `git` is what triggers the Xcode command line
> tools install. Accept the dialog, wait for it, then clone. If `install.sh`
> still finds them missing it prompts and exits — just run it again.

### What the full run restores

Everything tracked in this repo comes back automatically, because restoring
*is* just re-creating the symlinks:

- Homebrew + every package and app in the `Brewfile`, including the Claude
  desktop app and Claude Code (`claude`)
- Oh My Zsh, then shell, git, terminal, Hammerspoon and `mise` configs
- SSH client config, GitHub CLI prefs, Claude Code instructions
- Language runtimes via `mise`
- macOS system defaults (prompted)

### What you have to do by hand

Only the things deliberately kept out of a public repo, plus whatever macOS
won't let a script touch. See [Manual steps](#manual-steps) for the full list —
the short version is: install Raycast, sign into 1Password, Claude Code and
VSCode Settings Sync, import Raycast settings, and grant Hammerspoon
accessibility permission.

The end of `install.sh` prints a checklist of whatever is still left —
re-run `./install.sh --todo` to see it again.

### Partial runs

```bash
./install.sh --links    # just re-link dotfiles
./install.sh --brew     # just sync Homebrew packages
./install.sh --macos    # just apply system defaults
./install.sh --todo     # just list the manual steps still left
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
| `hammerspoon/init.lua` | `~/.hammerspoon/init.lua` | Window management |
| `vorssaint/settings.plist` | `~/.config/vorssaint/settings.plist` | Vorssaint menu bar utilities |
| `ssh/config` | `~/.ssh/config` | SSH hosts — **no key material** |
| `gh/config.yml` | `~/.config/gh/config.yml` | GitHub CLI prefs and aliases |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Global instructions for Claude Code |
| `claude/settings.json` | `~/.claude/settings.json` | Claude Code prefs |
| `Brewfile` | — | Every package and app |
| `macos/defaults.sh` | — | System preferences |
| `lib/link.sh` | — | Symlink helper used by `install.sh` |

### Editors

**VSCode config is deliberately not in this repo.** Built-in Settings Sync
already covers settings, keybindings, snippets, extensions, profiles and tasks
— signing in restores all of it, and duplicating it here would just create two
sources of truth that drift apart.

The Brewfile installs the app; Settings Sync does the rest.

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

## What is deliberately *not* here

**This repo is public.** Nothing with a credential in it gets committed, even
when a config file next to it does:

| Not committed | Why / how to restore |
|---|---|
| `~/.ssh/id_*` | Private keys. `gh auth login` mints a fresh one for GitHub. |
| `~/.config/gh/hosts.yml` | OAuth token. Re-auth with `gh auth login`. |
| `~/.npmrc` | Registry auth tokens, if a project ever needs them. |
| `~/.zsh_history` | Can contain pasted secrets. |
| `~/.kube/config` | Cluster creds. Regenerate from the cloud CLI. |
| VSCode settings | Handled by Settings Sync — sign in and it all comes back. |

## Manual steps

Things `install.sh` can't do:

- **App Store apps** — Xcode and anything else bought there
- **Xcode license** — `sudo xcodebuild -license`
- **1Password** — sign in
- **VSCode Settings Sync** — sign in via the accounts icon in the bottom-left;
  this is what restores settings, keybindings, snippets and extensions
- **Terminal font** — already set in `ghostty/config`; nothing to do. The
  Brewfile installs the font, and the config selects it by exact family name.
  If glyphs render as boxes, check the name matches:
  `ghostty +list-fonts | grep -i fira`
- **Repo remote** — the initial clone is over HTTPS; once `gh auth login` has
  set up a key, switch it:
  `git remote set-url origin git@github.com:joelchelliah/dotfiles.git`
- **Raycast** — not in the Brewfile (the cask crashes on sleep); download it
  from [raycast.com](https://www.raycast.com). Settings live in the app, not
  this repo: with Raycast Pro, sign in and turn on Cloud Sync; otherwise run
  *Export Settings & Data* on the old Mac and import the `.rayconfig` here.
  Tip: turn on scheduled exports (Settings → Advanced → Export) so there's
  always a recent backup
- **Claude Code login** — run `claude` once and log in in the browser; check
  with `claude doctor`. Updates itself via `brew upgrade` thanks to
  `zsh/custom/claude.zsh`
- **IntelliJ IDEA** — the Brewfile installs JetBrains Toolbox, not the IDE.
  Open Toolbox, log in with your JetBrains account (that's the licence), and
  install IntelliJ from there; Toolbox keeps it updated. Turn on
  *Backup and Sync* in IntelliJ to restore settings and plugins
- **Hammerspoon** — needs Accessibility permission granted in System Settings
  on first launch; nothing can script that
- **Vorssaint** — settings are applied from `vorssaint/settings.plist` at
  every launch, so changes made in the app are lost on restart unless saved:
  Settings → Advanced → Backup → *Save to settings file…*, then commit.
  Permissions are granted per feature in the app
