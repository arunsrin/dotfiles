# WezTerm Startup & Cheat-Sheet Guide

WezTerm replaces Windows Terminal as a GPU-accelerated, Lua-programmable terminal emulator and built-in multiplexer for **PowerShell 7** and **Ubuntu (WSL)**.

- **Tracked Config**: [`.config/wezterm/wezterm.lua`](../.config/wezterm/wezterm.lua)
- **Active Windows Location**: `~/.config/wezterm/wezterm.lua` (auto-reloads whenever you save the file)
- **Official Config Docs**: [wezterm.org/config/files.html](https://wezterm.org/config/files.html)

---

## 1. What Was Ported from Windows Terminal

Every setting from your Windows Terminal configuration (`settings.json` and `Terminal_settings.json`) is mirrored in `wezterm.lua`:

| Setting | Windows Terminal | WezTerm (`wezterm.lua`) |
| :--- | :--- | :--- |
| **Default Shell** | PowerShell 7 (`~/bin/PowerShell/7/pwsh.exe`) | `default_prog` using `~/bin/PowerShell/7/pwsh.exe -NoLogo` (sources `$PROFILE` automatically) |
| **Starting Directory** | `%USERPROFILE%` (PowerShell) / `//wsl$/Ubuntu/home/arunsrin` (Ubuntu) | `default_cwd = wezterm.home_dir` (local) / `dom.default_cwd = '~'` (`WSL:Ubuntu`) |
| **Window Size** | Default | Full screen on launch (`gui-startup` → `ToggleFullScreen`; <kbd>Alt</kbd>+<kbd>Enter</kbd> toggles out) |
| **Profiles** | PowerShell 7, Ubuntu (WSL), Windows PowerShell, Command Prompt | `launch_menu` + `wsl_domains` (`WSL:Ubuntu`) — right-click `+` in tab bar to pick! |
| **Font** | `FiraCode Nerd Font` (size 11) + `Hack` | WezTerm built-in default (`JetBrains Mono` 12pt + `Symbols Nerd Font Mono`) |
| **Color Scheme & Opacity** | `Ubuntu-ColorScheme` / `Solarized Light` | Custom `HackerGreen` (black/phosphor-green) at **75% opacity** + Windows 11 `Acrylic` blur; cycle `HackerGreen` → `Ubuntu` → `Solarized Light (Gogh)` via <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>T</kbd> or <kbd>Leader</kbd> <kbd>t</kbd> |
| **Tabs & Chrome** | `showTabsInTitlebar: false` | `use_fancy_tab_bar = true` (clickable `+` / `×`, right-click `+` launcher, Nerd-Font status badges), vertical scrollbar enabled |
| **Copy / Paste** | `Ctrl+C` (smart copy), `Ctrl+V` (paste), `copyOnSelect: false` | Smart `Ctrl+C` (copies if text selected, else sends `SIGINT`), `Ctrl+V` paste, right-click smart copy/paste, auto-copy on select disabled |
| **Find** | `Ctrl+Shift+F` | `Ctrl+Shift+F` (`Search`) |
| **Auto-Split Pane** | `Alt+Shift+D` (`split: auto`, `duplicate`) | `Alt+Shift+D` (splits horizontally if wider, vertically if taller) |

> **Why the Leader key is `Ctrl+B` instead of `Ctrl+A`:** Your `.tmux.conf` uses `Ctrl+A`, **but** both Emacs (`C-a`) and PowerShell `PSReadLine` Emacs mode (`Ctrl+A`) rely on `Ctrl+A` to jump to the start of a line (and `Ctrl+Space` is reserved for voice-to-text). Using **`Ctrl+B`** (standard `tmux` default) works reliably with CapsLock mapped to Left Ctrl and keeps `Ctrl+A`, `Ctrl+E`, `Ctrl+K`, `Ctrl+R`, `Ctrl+T`, and `Ctrl+Space` conflict-free. (Tap `Ctrl+B` twice to send a literal `Ctrl+B` if ever needed in Emacs.)

---

## 2. Pane Tiling, Switching & Resizing

You can manage panes either with **direct chords** (no leader) or with **`Leader` (`Ctrl+B`)** tmux-style sequences (2s timeout; `LEADER` badge appears in the top-right status bar).

### Splitting & Closing Panes

| Chord | Action | Notes |
| :--- | :--- | :--- |
| <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>D</kbd> | **Smart auto-split** | Splits left/right if pane is wide, top/bottom if tall (WT muscle memory) |
| <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>\|</kbd> or <kbd>Leader</kbd> <kbd>\|</kbd> | **Split Horizontal** | New pane side-by-side (left \| right) |
| <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>-</kbd> or <kbd>Leader</kbd> <kbd>-</kbd> | **Split Vertical** | New pane stacked (top / bottom) |
| <kbd>Leader</kbd> <kbd>Shift</kbd>+<kbd>U</kbd> | **Split with Ubuntu WSL** | Opens a WSL Ubuntu pane right next to your PowerShell pane |
| <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>W</kbd> or <kbd>Leader</kbd> <kbd>x</kbd> | **Close active pane** | Prompts for confirmation |

### Switching, Zooming & Rearranging Panes

| Chord | Action | Notes |
| :--- | :--- | :--- |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Arrows</kbd> | **Switch pane** | Built-in directional focus (`Left` / `Right` / `Up` / `Down`) |
| <kbd>Leader</kbd> <kbd>h</kbd>/<kbd>j</kbd>/<kbd>k</kbd>/<kbd>l</kbd> (or Arrows) | **Switch pane** | Vim-style directional focus |
| <kbd>Leader</kbd> <kbd>p</kbd> | **Pane Select** | Overlays letter labels (`a`, `s`, `d`, `f`) on every pane — press 1 key to jump |
| <kbd>Leader</kbd> <kbd>s</kbd> | **Swap Panes** | Pick another pane's label to swap positions with the active pane |
| <kbd>Leader</kbd> <kbd>Shift</kbd>+<kbd>R</kbd> | **Rotate Panes** | Rotates pane contents clockwise within the current layout |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Z</kbd> or <kbd>Leader</kbd> <kbd>z</kbd> | **Toggle Pane Zoom** | Maximizes active pane to full tab; press again to restore layout |

### Resizing Panes

- **Quick nudge**: <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Alt</kbd>+<kbd>Arrows</kbd> (WezTerm default)
- **Persistent Resize Mode**: Press <kbd>Leader</kbd> <kbd>r</kbd> (`MODE: resize_pane` shows in the top-right bar). Tap <kbd>h</kbd>/<kbd>j</kbd>/<kbd>k</kbd>/<kbd>l</kbd> or Arrow keys repeatedly to resize in larger steps, then press <kbd>Esc</kbd>, <kbd>Enter</kbd>, or <kbd>q</kbd> to exit.

> **Visual cue:** Inactive panes are subtly dimmed (`inactive_pane_hsb`), so your active pane always stands out without squinting at thin border lines.

---

## 3. Tabs, Shells & WSL Integration

| Chord | Action |
| :--- | :--- |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>T</kbd> | New tab in the **same domain & directory** (PowerShell stays PowerShell; WSL stays in your Linux CWD!) |
| <kbd>Leader</kbd> <kbd>u</kbd> | New **Ubuntu (WSL)** tab (starts in `~`) |
| <kbd>Leader</kbd> <kbd>Shift</kbd>+<kbd>P</kbd> | New **PowerShell 7** tab |
| <kbd>Leader</kbd> <kbd>Shift</kbd>+<kbd>L</kbd> | Open **Fuzzy Launcher** (switch/spawn PowerShell 7, Ubuntu WSL, Command Prompt, tabs, workspaces) |
| <kbd>Ctrl</kbd>+<kbd>Tab</kbd> / <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Tab</kbd> | Next / previous tab |
| <kbd>Leader</kbd> <kbd>Tab</kbd> | Jump to **last active tab** (like `C-a C-a` in tmux/screen) |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>1</kbd>..`9` | Jump directly to tab 1..9 |
| <kbd>Leader</kbd> <kbd>,</kbd> | **Rename current tab** interactively |
| <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>W</kbd> | Close current tab (with confirmation) |

---

## 4. WezTerm Features Windows Terminal Doesn't Have

### 1. Workspaces (Project Context Switching)
Workspaces are named collections of tabs and pane layouts inside one WezTerm instance — like having separate virtual desktops inside your terminal (e.g., `dotfiles`, `k8s`, `blog`).
- <kbd>Leader</kbd> <kbd>n</kbd>: Prompt for a workspace name to create/switch into it.
- <kbd>Leader</kbd> <kbd>w</kbd>: Fuzzy-find and switch between active workspaces.
- The active workspace (`ws:default`) is always displayed in the top-right status bar.

### 2. Quick Select & Custom Patterns (<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>Space</kbd>, <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>F</kbd>, or <kbd>Leader</kbd> <kbd>f</kbd>)
Scans all visible text in the pane and tags matches with a 1–2 letter hint. Press the hint letters to copy the match straight to your clipboard — zero mouse dragging required.

**Built-in defaults** already match URLs, git commit SHAs, Unix paths, IPv4/IPv6 addresses, and UUIDs. Your [`wezterm.lua`](../.config/wezterm/wezterm.lua) adds explicit & extra patterns on top:
- **URLs** (`https://...` including ports, query strings, and fragments)
- **Unix-style paths** (`/home/arunsrin/...`, `~/code/dotfiles`, `./scripts/test.sh`, `../foo`)
- **Windows drive paths** (`C:\Users\gnuar\code\dotfiles`)
- **Filenames with extensions** (`wezterm.lua`, `README.md`, `settings.json`)
- **Semantic versions** (`v1.2.3`, `2.4.1-rc1`)
- **Issue / ticket keys** (`PROJ-1234`, `GH-42`)
- **Kubernetes pod names** (`api-7d9f6b8c4-x9k2p`)
- **Localhost ports** (`localhost:1313`, `127.0.0.1:8080`)
- **Email addresses**

**Adding your own patterns:** Add Rust-style regex strings to `config.quick_select_patterns` in [`wezterm.lua`](../.config/wezterm/wezterm.lua) (remember to double-escape backslashes in Lua strings like `'\\d'`):

```lua
config.quick_select_patterns = {
  -- Hex color codes (e.g. #33ff66)
  '#[0-9a-fA-F]{6}\\b',
  -- AWS ARNs
  'arn:aws:[a-z0-9-]+:[a-z0-9-]*:\\d{0,12}:[^\\s"\']+',
  -- Docker image:tag references
  '\\b[a-z0-9._/-]+:[a-zA-Z0-9._-]+\\b',
  -- Extract only inside a capture group (e.g. text inside double quotes):
  -- '"([^"\\n]{4,})"',
}
```

### 3. Status Bar Alerts & Tab Indicators
The top-right status bar displays live badges (without theme clutter):
- **`MODE` / `LEADER`**: Highlights in bright green/amber when `Leader` or `resize_pane` mode is active.
- **`BELL`**: Appears in amber when any pane triggers a terminal bell (`\a`) and stays visible for 15 seconds (or until focused); background tabs also show a bell icon or `●` unseen-output dot.
- **Process, Workspace, Domain, Battery & Clock**: Active foreground process, workspace (`ws:default`), `local` / `WSL:Ubuntu`, battery %, and time.

### 4. Vim-Style Copy Mode (<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>X</kbd> or <kbd>Leader</kbd> <kbd>[</kbd>)
Turns your terminal scrollback into a keyboard-navigable buffer:
- Move with <kbd>h</kbd>/<kbd>j</kbd>/<kbd>k</kbd>/<kbd>l</kbd>, <kbd>w</kbd>/<kbd>b</kbd>, <kbd>Ctrl+u</kbd>/<kbd>Ctrl+d</kbd>, <kbd>g</kbd>/<kbd>G</kbd>, or search with <kbd>/</kbd>.
- Start selection with <kbd>v</kbd> (character), <kbd>Shift+V</kbd> (line), or <kbd>Ctrl+V</kbd> (rectangular block).
- Press <kbd>y</kbd> to copy to clipboard and exit Copy Mode.

### 5. Command Palette (<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>P</kbd>)
Fuzzy-searchable palette of every WezTerm action (split panes, rename tabs, clear scrollback, toggle full screen, launch shells, reload config) — great while learning shortcuts.

### 6. Native WSL & SSH Domain Awareness
Unlike Windows Terminal (which invokes `wsl.exe` as an opaque subprocess), WezTerm understands `WSL:Ubuntu` as a first-class domain:
- Opening a new tab (<kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>T</kbd>) or splitting a pane inside a WSL tab automatically stays inside `WSL:Ubuntu` **at the exact Linux directory** you were in.
- You can also connect straight to remote hosts via `wezterm ssh user@host` or run a persistent `wezterm-mux-server` so sessions survive even if you close the GUI window.

### 7. Built-in CLI Utilities (`wezterm.exe`)
- `wezterm imgcat image.png` — Render images inline directly in the terminal.
- `wezterm record` / `wezterm replay <cast>` — Record and play back terminal sessions (asciicast).
- `wezterm show-keys --lua` — Inspect every active keybinding (default + custom).
- <kbd>Alt</kbd>+<kbd>Shift</kbd>+<kbd>T</kbd> (or <kbd>Leader</kbd> <kbd>t</kbd>) — Live-cycle themes (**HackerGreen** → **Ubuntu** → **Solarized Light**) without editing config.
- **Fancy Tab Bar & Right-Click Actions** — Clickable `+` / `×` tab controls, middle-click tab close, right-click `+` for the profile launcher, and right-click in panes for smart copy/paste.
- <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>R</kbd> — Force-reload `wezterm.lua` (also reloads automatically on save).
- <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>L</kbd> — Open the Debug Overlay (Lua REPL & error log if testing config tweaks).
