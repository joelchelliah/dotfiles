# Hammerspoon Window Management

Automatic window layouts and keyboard shortcuts for managing windows across multiple screens.

## 🛠️ Getting Started

1. **Pull & install:**
   ```bash
   cd ~/src/dotfiles
   git pull

   ./install.sh
   ```

   This will install Hammerspoon via Homebrew and symlink the config to `~/.hammerspoon/init.lua`.

3. **Grant Accessibility permissions:**
   - Open System Settings → Privacy & Security → Accessibility
   - Add Hammerspoon and enable it (required for keyboard shortcuts to work)

4. **Start Hammerspoon:**
   - Should auto-start after installation
   - Or open manually from Applications
   - Click menu bar icon → Reload Config

## 🚀 Shortcuts

All layouts use the keyboard shortcut: **Cmd+Alt+Ctrl** + key.

Edit the `layouts` table in [layouts.lua](layouts.lua) to update window layouts for various screen setups, and [keyboard.lua](keyboard.lua) to change shortcuts. [init.lua](init.lua) wires them together.

### Window Layout
| Shortcut | Action |
|----------|--------|
| `Cmd+Alt+Ctrl+W` | Apply **Work** layout |
| `Cmd+Alt+Ctrl+H` | Apply **Home Office** layout |
| `Cmd+Alt+Ctrl+L` | Apply **Laptop Only** layout |
| `Cmd+Alt+Ctrl+A` | **Auto-detect** and apply layout |

### Window Movement
| Shortcut | Action |
|----------|--------|
| `Cmd+Alt+Ctrl+Left` | Snap window to left half |
| `Cmd+Alt+Ctrl+Right` | Snap window to right half |
| `Cmd+Alt+Ctrl+Up` | Snap window to top half |
| `Cmd+Alt+Ctrl+Down` | Snap window to bottom half |
| `Cmd+Alt+Ctrl+F` | Maximize window (fullscreen) |

### Screen Management
| Shortcut | Action |
|----------|--------|
| `Cmd+Alt+Ctrl+N` | Move window to next screen |
| `Cmd+Alt+Ctrl+P` | Move window to previous screen |

### Debug
| Shortcut | Action |
|----------|--------|
| `Cmd+Alt+Ctrl+D` | Show focused window's app name and title |
