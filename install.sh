#!/usr/bin/env bash
#
# Set up a Mac from this repo. Safe to re-run at any time — every step checks
# before it acts, and existing files are backed up rather than overwritten.
#
#   ./install.sh              full run
#   ./install.sh --links      just re-link dotfiles
#   ./install.sh --brew       just sync Homebrew packages
#

set -euo pipefail

# Resolve the repo root from this script's own location, so the repo works
# regardless of where it was cloned.
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES

source "$DOTFILES/lib/link.sh"

# ── output helpers ────────────────────────────────────────────────────────────

bold=$(tput bold 2>/dev/null || true)
dim=$(tput dim 2>/dev/null || true)
green=$(tput setaf 2 2>/dev/null || true)
yellow=$(tput setaf 3 2>/dev/null || true)
reset=$(tput sgr0 2>/dev/null || true)

step() { printf '\n%s▶ %s%s\n' "$bold" "$1" "$reset"; }
info() { printf '  %s%s%s\n' "$dim" "$1" "$reset"; }
ok()   { printf '  %s✓%s %s\n' "$green" "$reset" "$1"; }
warn() { printf '  %s⚠%s  %s\n' "$yellow" "$reset" "$1"; }

confirm() {
  local answer
  read -r -p "  $1 [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]]
}

# ── steps ─────────────────────────────────────────────────────────────────────

install_xcode_tools() {
  step "Xcode command line tools"
  if xcode-select -p >/dev/null 2>&1; then
    ok "already installed"
  else
    info "a dialog will open — accept it, then re-run this script"
    xcode-select --install || true
    exit 0
  fi
}

install_homebrew() {
  step "Homebrew"
  if command -v brew >/dev/null 2>&1; then
    ok "already installed"
  else
    info "installing..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  # Apple Silicon installs to /opt/homebrew, which isn't on PATH until a shell
  # picks up the shellenv. Do it now so the rest of this script can use brew.
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
}

install_packages() {
  step "Homebrew packages"

  # Third-party taps must be trusted before their formulae can be loaded.
  if ! brew tap | grep -qx 'supabase/tap'; then
    brew tap supabase/tap
  fi
  brew trust supabase/tap >/dev/null 2>&1 || true

  # Casks are adopted via sudo. With no TTY, that sudo fails AND Homebrew then
  # PURGES the existing app — silently deleting a hand-installed app. Refuse to
  # run cask installs unless we can actually prompt.
  if [[ ! -t 0 ]]; then
    warn "not an interactive terminal — installing formulae only"
    warn "run './install.sh --brew' from a real terminal to handle apps"
    # HOMEBREW_BUNDLE_CASK_SKIP takes a list of casks to skip; passing every
    # cask in the Brewfile skips them all. (`--formula` is not valid here.)
    local all_casks
    all_casks="$(brew bundle list --file="$DOTFILES/Brewfile" --cask 2>/dev/null | tr '\n' ' ')"
    HOMEBREW_BUNDLE_CASK_SKIP="$all_casks" \
      brew bundle install --file="$DOTFILES/Brewfile" --no-upgrade || \
      warn "some formulae failed — see above"
    return 0
  fi

  info "this can take a while on a fresh machine"
  # Don't abort the whole install if one cask fails — a hand-installed app can
  # refuse adoption on a permissions prompt. Everything else still gets set up.
  if brew bundle install --file="$DOTFILES/Brewfile" --no-upgrade; then
    ok "Brewfile synced"
  else
    warn "some packages failed — see above; re-run './install.sh --brew' after fixing"
  fi
  info "run 'brew bundle cleanup --file=$DOTFILES/Brewfile' to list unmanaged packages"
}

install_oh_my_zsh() {
  step "Oh My Zsh"
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    ok "already installed"
    return
  fi
  # --unattended so it doesn't chsh or launch a subshell mid-script. It would
  # also write its own .zshrc; ours gets linked over it in the next step.
  RUNZSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  ok "installed"
}

create_local_files() {
  step "Machine-local config"

  # user.email is committed in git/gitconfig, so no prompt is needed. This file
  # is only for per-machine overrides (a different address, work-specific
  # settings); git/gitconfig includes it, and it wins over the committed values.
  if [[ -f "$HOME/.gitconfig.local" ]]; then
    # shellcheck disable=SC2088  # display text, not a path
    ok "~/.gitconfig.local exists"
  else
    cat > "$HOME/.gitconfig.local" <<'EOF'
# Machine-local git config. NOT committed to dotfiles.
# Optional: overrides anything in git/gitconfig. e.g. a different address:
#   [user]
#   	email = other@example.com
EOF
    ok "created ~/.gitconfig.local"
  fi

  if [[ -f "$HOME/.zshrc.local" ]]; then
    # shellcheck disable=SC2088  # display text, not a path
    ok "~/.zshrc.local exists"
  else
    cat > "$HOME/.zshrc.local" <<'EOF'
# Machine-local zsh config. NOT committed to dotfiles.
# Sourced at the end of ~/.zshrc, so it can override anything above it.
# Put tokens, work-specific paths and per-machine tweaks here.
EOF
    ok "created ~/.zshrc.local"
  fi

  # zsh/zshrc defaults DOTFILES to ~/src/dotfiles. If this clone lives anywhere
  # else, record the real path so the shell can find it.
  if [[ "$DOTFILES" != "$HOME/src/dotfiles" ]] && ! grep -q 'export DOTFILES=' "$HOME/.zshrc.local"; then
    printf '\n# This clone is not at the default ~/src/dotfiles.\nexport DOTFILES="%s"\n' \
      "$DOTFILES" >> "$HOME/.zshrc.local"
    warn "clone is at $DOTFILES — recorded in ~/.zshrc.local"
  fi
}

link_dotfiles() {
  step "Symlinks"
  # `|| true` so one missing source doesn't abort the run under `set -e`.
  # link() already prints a clear ✗ for anything it skips.
  local failed=0
  link "$DOTFILES/zsh/zshrc"        "$HOME/.zshrc"                    || failed=1
  link "$DOTFILES/zsh/p10k.zsh"     "$HOME/.p10k.zsh"                 || failed=1
  link "$DOTFILES/git/gitconfig"    "$HOME/.gitconfig"                || failed=1
  link "$DOTFILES/git/ignore"       "$HOME/.config/git/ignore"        || failed=1
  link "$DOTFILES/ghostty/config"   "$HOME/.config/ghostty/config"    || failed=1
  link "$DOTFILES/mise/config.toml" "$HOME/.config/mise/config.toml"  || failed=1
  link "$DOTFILES/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua" || failed=1

  # gh rewrites config.yml by replacing it, which can turn this link back into
  # a plain file. Harmless — just re-run './install.sh --links' if it drifts.
  link "$DOTFILES/gh/config.yml"    "$HOME/.config/gh/config.yml"     || failed=1

  # Claude Code: global instructions and UI prefs only. Everything else under
  # ~/.claude (sessions, plugins, caches) is machine state and regenerates.
  link "$DOTFILES/claude/CLAUDE.md"     "$HOME/.claude/CLAUDE.md"     || failed=1
  link "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json" || failed=1

  # ssh/config holds no key material — just hosts and ports. The keys
  # themselves are never in this repo.
  link "$DOTFILES/ssh/config"       "$HOME/.ssh/config"               || failed=1
  chmod 700 "$HOME/.ssh" 2>/dev/null || true

  (( failed )) && warn "some links were skipped — see ✗ above"
  return 0
}

setup_runtimes() {
  step "Language runtimes (mise)"
  if ! command -v mise >/dev/null 2>&1; then
    warn "mise not installed — skipping"
    return
  fi
  # Installs whatever mise/config.toml pins (node, java, ...).
  mise install
  ok "$(mise ls --current 2>/dev/null | wc -l | tr -d ' ') tools ready"
}

setup_github() {
  step "GitHub CLI"
  if ! command -v gh >/dev/null 2>&1; then
    warn "gh not installed — skipping"
    return
  fi
  if gh auth status >/dev/null 2>&1; then
    ok "already authenticated"
  else
    info "this also sets up git credentials and an SSH key"
    if confirm "log in to GitHub now?"; then
      gh auth login
    else
      info "skipped — run 'gh auth login' later"
    fi
  fi
}

apply_macos_defaults() {
  step "macOS system defaults"
  local script="$DOTFILES/macos/defaults.sh"
  if [[ ! -f "$script" ]]; then
    info "no macos/defaults.sh — skipping"
    return
  fi
  info "changes Finder, Dock, keyboard and screenshot behaviour"
  if confirm "apply macOS defaults?"; then
    bash "$script"
  else
    info "skipped — run '$script' later"
  fi
}

# ── main ──────────────────────────────────────────────────────────────────────

main() {
  case "${1:-}" in
    --links)
      link_dotfiles
      ;;
    --brew)
      install_homebrew
      install_packages
      ;;
    --macos)
      apply_macos_defaults
      ;;
    -h|--help)
      sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    "")
      printf '%sSetting up from %s%s\n' "$bold" "$DOTFILES" "$reset"
      install_xcode_tools
      install_homebrew
      install_packages
      install_oh_my_zsh
      create_local_files
      link_dotfiles
      setup_runtimes
      setup_github
      apply_macos_defaults

      step "Done"
      info "open a new terminal to pick everything up"
      ;;
    *)
      printf 'unknown option: %s (try --help)\n' "$1" >&2
      exit 1
      ;;
  esac
}

main "$@"
