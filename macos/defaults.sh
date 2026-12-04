#!/usr/bin/env bash
#
# macOS system defaults. Safe to re-run — every setting is declarative.
# Run directly, or via `./install.sh --macos`.

set -euo pipefail

echo "Applying macOS defaults..."

# Ask for sudo up front, and keep it alive for the duration.
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# ── General UI ────────────────────────────────────────────────────────────────

# Don't reopen windows when re-launching apps
defaults write NSGlobalDomain NSQuitAlwaysKeepsWindows -bool false

# Don't automatically terminate inactive apps
defaults write NSGlobalDomain NSDisableAutomaticTermination -bool true

# Expand save and print panels by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Quit the printer app once print jobs finish
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Check for software updates daily rather than weekly
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

# ── Keyboard & input ──────────────────────────────────────────────────────────

# Disable smart quotes and dashes — they mangle code
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Full keyboard access for all controls (Tab through modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Key repeat instead of the press-and-hold accent picker
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Fast key repeat
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Trackpad & mouse speed
defaults write -g com.apple.trackpad.scaling 2
defaults write -g com.apple.mouse.scaling 2.5

# Magic Mouse: secondary click → "Click right side". Both domains are needed
# (the Bluetooth driver one and the one System Settings reads).
# Takes effect after logging out and back in (or reconnecting the mouse).
defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string TwoButton
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode -string TwoButton

# Turn off "natural" scrolling. One global switch: macOS applies it to both
# trackpad and mouse. Takes effect after logging out and back in.
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# ── Finder ────────────────────────────────────────────────────────────────────

# Show all filename extensions, and don't warn when changing them
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Column view everywhere by default
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

# Search the current folder by default, not the whole Mac
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Show the path bar and status bar
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Show external drives on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true

# Allow text selection in Quick Look
defaults write com.apple.finder QLEnableTextSelection -bool true

# Don't litter network volumes with .DS_Store files
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Snap-to-grid for desktop and icon views
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:arrangeBy grid" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Set :StandardViewSettings:IconViewSettings:arrangeBy grid" \
  ~/Library/Preferences/com.apple.finder.plist 2>/dev/null || true

# ── Dock & Mission Control ────────────────────────────────────────────────────

defaults write com.apple.dock tilesize -int 36

# Auto-hide with no delay
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0

# Faster Mission Control, grouped by app
defaults write com.apple.dock expose-animation-duration -float 0.1
defaults write com.apple.dock expose-group-by-app -bool true

# Don't rearrange Spaces by most recent use
defaults write com.apple.dock mru-spaces -bool false

# ── Screenshots ───────────────────────────────────────────────────────────────

mkdir -p "$HOME/Desktop/Screenshots"
defaults write com.apple.screencapture location "$HOME/Desktop/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ── Mail ──────────────────────────────────────────────────────────────────────

# Copy addresses as `foo@example.com`, not `Foo Bar <foo@example.com>`
defaults write com.apple.mail AddressesIncludeNameOnPasteboard -bool false

# ── Time Machine ──────────────────────────────────────────────────────────────

# Don't offer new disks as backup volumes
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

# ── Apply ─────────────────────────────────────────────────────────────────────

for app in Finder Dock SystemUIServer; do
  killall "$app" >/dev/null 2>&1 || true
done

echo "Done. Some changes need a logout or restart to take effect."
