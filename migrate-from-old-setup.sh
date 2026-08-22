#!/usr/bin/env bash
#
# One-time migration for a machine still on the OLD dotfiles layout, where:
#   - zsh config came from the separate oh-my-zsh-custom repo
#   - it was cloned into ~/.oh-my-zsh/custom
#   - ~/.zshrc and ~/.p10k.zsh pointed into that clone
#   - powerlevel10k / zsh-autosuggestions were git clones, not brew packages
#
# Everything is backed up before anything is removed. Safe to re-run.
#
#   ./migrate-from-old-setup.sh
#
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/dotfiles-migration-backup-$(date +%Y%m%d-%H%M%S)"

bold=$(tput bold 2>/dev/null || true); reset=$(tput sgr0 2>/dev/null || true)
green=$(tput setaf 2 2>/dev/null || true); yellow=$(tput setaf 3 2>/dev/null || true)
step() { printf '\n%s▶ %s%s\n' "$bold" "$1" "$reset"; }
ok()   { printf '  %s✓%s %s\n' "$green" "$reset" "$1"; }
warn() { printf '  %s⚠%s  %s\n' "$yellow" "$reset" "$1"; }
info() { printf '    %s\n' "$1"; }

mkdir -p "$BACKUP"

# ── 1. rescue anything uncommitted in the old zsh clone ───────────────────────

step "Old oh-my-zsh-custom clone"
OLD_CUSTOM="$HOME/.oh-my-zsh/custom"

if [[ -d "$OLD_CUSTOM/.git" ]]; then
  if [[ -n "$(git -C "$OLD_CUSTOM" status --porcelain 2>/dev/null)" ]]; then
    warn "the old clone has UNCOMMITTED changes:"
    git -C "$OLD_CUSTOM" status --short | sed 's/^/      /'
    info "they are preserved in the backup below — review before discarding"
  fi
  if [[ -n "$(git -C "$OLD_CUSTOM" log --branches --not --remotes --oneline 2>/dev/null)" ]]; then
    warn "the old clone has UNPUSHED commits:"
    git -C "$OLD_CUSTOM" log --branches --not --remotes --oneline | sed 's/^/      /'
    info "port anything you still want into $DOTFILES/zsh/custom/"
  fi
  mv "$OLD_CUSTOM" "$BACKUP/oh-my-zsh-custom"
  mkdir -p "$OLD_CUSTOM"
  ok "moved to $BACKUP/oh-my-zsh-custom"
elif [[ -d "$OLD_CUSTOM" ]]; then
  ok "not a git clone — leaving alone"
else
  mkdir -p "$OLD_CUSTOM"
  ok "nothing to migrate"
fi

# ── 2. remove stale symlinks pointing into the old clone ──────────────────────

step "Stale symlinks"
for f in "$HOME/.zshrc" "$HOME/.p10k.zsh" "$HOME/.gitconfig"; do
  if [[ -L "$f" ]]; then
    target="$(readlink "$f")"
    case "$target" in
      *"/.oh-my-zsh/custom/"*|*"/dotfiles/.gitconfig")
        rm "$f"
        ok "removed $(basename "$f") -> $target"
        ;;
      *) ok "$(basename "$f") already points elsewhere — install.sh will fix it" ;;
    esac
  fi
done

# ── 3. preserve secrets that used to live in the old clone ────────────────────

step "Machine-local config"
OLD_SECRET="$BACKUP/oh-my-zsh-custom/secret.zsh"
if [[ -f "$OLD_SECRET" ]]; then
  if [[ -f "$HOME/.zshrc.local" ]]; then
    # shellcheck disable=SC2088  # display text, not a path
    warn "~/.zshrc.local already exists — appending old secret.zsh"
    printf '\n# --- migrated from oh-my-zsh-custom/secret.zsh ---\n' >> "$HOME/.zshrc.local"
    cat "$OLD_SECRET" >> "$HOME/.zshrc.local"
  else
    { printf '# Machine-local zsh config. NOT committed.\n\n'; cat "$OLD_SECRET"; } > "$HOME/.zshrc.local"
  fi
  ok "secret.zsh -> ~/.zshrc.local"
else
  ok "no secret.zsh to migrate"
fi

# user.email is committed in git/gitconfig, so nothing to migrate. A machine
# that needs a different address can still set one in ~/.gitconfig.local,
# which git/gitconfig includes and which overrides the committed value.

# ── 4. hand off to install.sh ─────────────────────────────────────────────────

step "Running install.sh"
info "installs brew packages, links dotfiles, sets up mise"
"$DOTFILES/install.sh"

step "Done"
info "Backup:  $BACKUP"
info "Open a new terminal to pick everything up."
info ""
info "The old ~/.nvm, ~/.pyenv and ~/.rbenv are untouched. Once you've"
info "confirmed mise works, remove them:"
info "  brew uninstall nvm rbenv ruby-build pyenv"
info "  rm -rf ~/.nvm ~/.pyenv ~/.rbenv"
