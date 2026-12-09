-- =============================================================================
-- WezTerm Configuration (Windows + PowerShell 7 + WSL Ubuntu)
-- Ported from Windows Terminal settings.json and dotfiles/.tmux.conf
-- Config docs: https://wezterm.org/config/files.html
-- =============================================================================

local wezterm = require 'wezterm'
local act = wezterm.action
local nf = wezterm.nerdfonts

local config = {}
if wezterm.config_builder then
  config = wezterm.config_builder()
end

-- -----------------------------------------------------------------------------
-- 1. General, Window Size & UX Bells/Whistles
-- -----------------------------------------------------------------------------
config.automatically_reload_config = true
config.scrollback_lines = 10000
config.status_update_interval = 250
config.check_for_updates = false

-- Launch full screen on startup (Alt+Enter toggles out; swap ToggleFullScreen
-- for window:gui_window():maximize() if you prefer keeping the Windows taskbar visible)
wezterm.on('gui-startup', function(cmd)
  local _, pane, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():perform_action(act.ToggleFullScreen, pane)
end)

-- Scrollbar, cursor, visual bell & pane ergonomics
config.enable_scroll_bar = true
config.scroll_to_bottom_on_input = true
config.unzoom_on_switch_pane = true
config.default_cursor_style = 'BlinkingBlock'
config.cursor_blink_rate = 550
config.cursor_blink_ease_in = 'Constant'
config.cursor_blink_ease_out = 'Constant'

config.audible_bell = 'Disabled'
config.visual_bell = {
  fade_in_duration_ms = 75,
  fade_out_duration_ms = 75,
  target = 'BackgroundColor',
}

-- -----------------------------------------------------------------------------
-- 2. Default Shell & WSL Domains (ported from Windows Terminal)
-- -----------------------------------------------------------------------------
-- Default to PowerShell 7 (which automatically sources $PROFILE)
local pwsh_portable = wezterm.home_dir .. '\\bin\\PowerShell\\7\\pwsh.exe'
local f = io.open(pwsh_portable, 'r')
if f then
  f:close()
  config.default_prog = { pwsh_portable, '-NoLogo' }
else
  config.default_prog = { 'pwsh.exe', '-NoLogo' }
end
config.default_cwd = wezterm.home_dir

-- Auto-detect WSL distros and set Ubuntu default directory to ~ (/home/<user>)
local wsl_domains = wezterm.default_wsl_domains()
for _, dom in ipairs(wsl_domains) do
  if dom.name == 'WSL:Ubuntu' then
    dom.default_cwd = '~'
  end
end
config.wsl_domains = wsl_domains

-- Launch menu (right-click the '+' button in the fancy tab bar or Leader+Shift+L)
config.launch_menu = {
  {
    label = 'PowerShell 7',
    args = config.default_prog,
    domain = { DomainName = 'local' },
  },
  {
    label = 'Ubuntu (WSL)',
    domain = { DomainName = 'WSL:Ubuntu' },
  },
  {
    label = 'Windows PowerShell',
    args = { 'powershell.exe', '-NoLogo' },
    domain = { DomainName = 'local' },
  },
  {
    label = 'Command Prompt',
    args = { 'cmd.exe' },
    domain = { DomainName = 'local' },
  },
}

-- -----------------------------------------------------------------------------
-- 3. Typography (WezTerm built-in default: JetBrains Mono 12pt + Nerd Symbols)
-- -----------------------------------------------------------------------------
-- Intentionally using WezTerm's built-in default font & size (clear & crisp).

-- -----------------------------------------------------------------------------
-- 4. Colors, Hacker Black/Green Theme & 75% Translucent Backdrop
-- -----------------------------------------------------------------------------
local HACKER_SCHEME = 'HackerGreen'
local UBUNTU_SCHEME = 'Ubuntu'
local LIGHT_SCHEME = 'Solarized Light (Gogh)'

config.color_schemes = {
  [HACKER_SCHEME] = {
    foreground = '#33ff66',
    background = '#050805',
    cursor_bg = '#00ff66',
    cursor_fg = '#050805',
    cursor_border = '#00ff66',
    selection_fg = '#050805',
    selection_bg = '#33ff66',
    scrollbar_thumb = '#1f5c2e',
    split = '#1f5c2e',
    visual_bell = '#0c2b12',
    ansi = {
      '#0b120b', -- black
      '#ff4d4d', -- red (errors)
      '#00cc55', -- green
      '#ffd166', -- yellow (warnings)
      '#2eb872', -- blue-green
      '#4dd0a1', -- magenta/teal accent
      '#00e5b8', -- cyan
      '#a8e6b8', -- white (soft phosphor)
    },
    brights = {
      '#3a5e42', -- bright black (comments/muted)
      '#ff6b6b', -- bright red
      '#33ff66', -- bright green (hacker neon)
      '#ffe082', -- bright yellow
      '#52e09c', -- bright blue-green
      '#7af0c4', -- bright magenta/mint
      '#33ffdd', -- bright cyan
      '#e2ffe8', -- bright white
    },
  },
}

config.color_scheme = HACKER_SCHEME

-- 75% opacity + Windows 11 Acrylic blur behind the window
config.window_background_opacity = 0.75
config.win32_system_backdrop = 'Acrylic'

-- Dim inactive panes slightly so the focused pane stands out immediately
config.inactive_pane_hsb = {
  saturation = 0.85,
  brightness = 0.72,
}

-- -----------------------------------------------------------------------------
-- 5. Fancy Tab Bar & Window Frame (mouse-friendly tabs, +, close buttons)
-- -----------------------------------------------------------------------------
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.show_tab_index_in_tab_bar = true
config.show_new_tab_button_in_tab_bar = true

config.window_frame = {
  font = wezterm.font { family = 'Segoe UI', weight = 'DemiBold' },
  font_size = 10.5,
  active_titlebar_bg = '#071108',
  inactive_titlebar_bg = '#040804',
}

config.colors = {
  tab_bar = {
    inactive_tab_edge = '#16381c',
    active_tab = {
      bg_color = '#0d2612',
      fg_color = '#33ff66',
    },
    inactive_tab = {
      bg_color = '#071108',
      fg_color = '#5b9468',
    },
    inactive_tab_hover = {
      bg_color = '#0b1c0e',
      fg_color = '#a8e6b8',
    },
    new_tab = {
      bg_color = '#071108',
      fg_color = '#33ff66',
    },
    new_tab_hover = {
      bg_color = '#0d2612',
      fg_color = '#e2ffe8',
    },
  },
}

config.window_padding = {
  left = 8,
  right = 8,
  top = 6,
  bottom = 4,
}

-- Helper: smart auto-split along widest dimension (mirrors WT Alt+Shift+D)
local function smart_split(window, pane)
  local dim = pane:get_dimensions()
  if dim.pixel_height > dim.pixel_width then
    window:perform_action(act.SplitVertical { domain = 'CurrentPaneDomain' }, pane)
  else
    window:perform_action(act.SplitHorizontal { domain = 'CurrentPaneDomain' }, pane)
  end
end

-- Helper: cycle theme HackerGreen -> Ubuntu -> Solarized Light -> HackerGreen
local function cycle_color_scheme(window, _)
  local overrides = window:get_config_overrides() or {}
  local current = overrides.color_scheme or HACKER_SCHEME
  if current == HACKER_SCHEME then
    overrides.color_scheme = UBUNTU_SCHEME
  elseif current == UBUNTU_SCHEME then
    overrides.color_scheme = LIGHT_SCHEME
  else
    overrides.color_scheme = HACKER_SCHEME
  end
  window:set_config_overrides(overrides)
end

-- Track notification bells per pane so status & background tabs highlight alerts
local bell_panes = {}
local last_bell_time = 0

wezterm.on('bell', function(_, pane)
  local now = os.time()
  bell_panes[pane:pane_id()] = now
  last_bell_time = now
end)

-- Format tab titles with WSL badge, bell alert, and unseen-output dot
wezterm.on('format-tab-title', function(tab, _, _, _, _, max_width)
  local pane = tab.active_pane
  local title = tab.tab_title
  if not title or #title == 0 then
    title = pane.title
  end

  local has_bell = false
  local has_unseen = false
  for _, p in ipairs(tab.panes) do
    if tab.is_active then
      bell_panes[p.pane_id] = nil
    else
      if bell_panes[p.pane_id] then
        has_bell = true
      end
      if p.has_unseen_output then
        has_unseen = true
      end
    end
  end

  local domain = pane.domain_name or ''
  local prefix = ''
  if has_bell then
    prefix = prefix .. nf.md_bell_ring .. ' '
  elseif has_unseen then
    prefix = prefix .. '● '
  end
  if domain:find '^WSL:' then
    prefix = prefix .. '[WSL] '
  end

  local text = prefix .. title
  if #text > max_width then
    text = wezterm.truncate_right(text, max_width - 1) .. '…'
  end
  return {
    { Text = ' ' .. text .. ' ' },
  }
end)

-- Right status bar: MODE/LEADER, BELL alert, proc, workspace, domain, battery, clock
wezterm.on('update-right-status', function(window, pane)
  local elements = {}

  local function push_badge(bg, fg, text)
    table.insert(elements, { Background = { Color = bg } })
    table.insert(elements, { Foreground = { Color = fg } })
    table.insert(elements, { Text = ' ' .. text .. ' ' })
    table.insert(elements, 'ResetAttributes')
  end

  local key_table = window:active_key_table()
  if key_table then
    push_badge('#ffd166', '#050805', nf.md_keyboard .. ' ' .. key_table:upper())
  elseif window:leader_is_active() then
    push_badge('#33ff66', '#050805', nf.md_lightning_bolt .. ' LEADER')
  end

  -- Clear bell marker for the focused pane; keep global bell pill visible for 15s
  local active_id = pane:pane_id()
  bell_panes[active_id] = nil
  local bg_bell = next(bell_panes) ~= nil
  if bg_bell or (last_bell_time > 0 and (os.time() - last_bell_time) <= 15) then
    push_badge('#ffd166', '#050805', nf.md_bell_ring .. ' BELL')
  end

  -- Foreground process in active pane
  local proc = pane:get_foreground_process_name()
  if proc and proc ~= '' then
    local name = proc:gsub('^.*[/\\]', ''):gsub('%.exe$', '')
    if name ~= '' then
      push_badge('#091a0c', '#5b9468', nf.cod_gear .. ' ' .. name)
    end
  end

  local workspace = window:active_workspace()
  push_badge('#0d2612', '#33ff66', nf.cod_window .. ' ' .. workspace)

  local domain = pane:get_domain_name()
  if domain and domain ~= '' then
    local icon = domain:find '^WSL:' and nf.dev_ubuntu or nf.cod_terminal_powershell
    push_badge('#091a0c', '#a8e6b8', icon .. ' ' .. domain)
  end

  for _, b in ipairs(wezterm.battery_info()) do
    local pct = string.format('%.0f%%', b.state_of_charge * 100)
    local b_icon = (b.state == 'Charging' or b.state == 'Full') and nf.md_battery_charging or nf.md_battery
    push_badge('#071108', '#5b9468', b_icon .. ' ' .. pct)
  end

  push_badge('#071108', '#a8e6b8', nf.md_clock_outline .. ' ' .. wezterm.strftime '%H:%M')

  window:set_right_status(wezterm.format(elements))
end)

-- -----------------------------------------------------------------------------
-- 6. Keybindings
--    Leader = Ctrl+Shift+Space (leaves Ctrl+Space free for voice-to-text, Ctrl+A free for Emacs/PSReadLine)
-- -----------------------------------------------------------------------------
config.leader = { key = 'Space', mods = 'CTRL|SHIFT', timeout_milliseconds = 2000 }

config.keys = {
  -- Unbind default Ctrl+Shift+Space -> QuickSelect so Ctrl+Shift+Space acts cleanly as Leader
  { key = 'phys:Space', mods = 'CTRL|SHIFT', action = act.DisableDefaultAssignment },
  { key = 'f', mods = 'ALT|SHIFT', action = act.QuickSelect },

  -- --- Clipboard & Search (ported from Windows Terminal) ---
  -- Smart Ctrl+C: copy selection if active, otherwise send SIGINT (Ctrl+C)
  {
    key = 'c',
    mods = 'CTRL',
    action = wezterm.action_callback(function(window, pane)
      local sel = window:get_selection_text_for_pane(pane)
      if not sel or sel == '' then
        window:perform_action(act.SendKey { key = 'c', mods = 'CTRL' }, pane)
      else
        window:perform_action(act.CopyTo 'Clipboard', pane)
        window:perform_action(act.ClearSelection, pane)
      end
    end),
  },
  { key = 'v', mods = 'CTRL', action = act.PasteFrom 'Clipboard' },
  { key = 'f', mods = 'CTRL|SHIFT', action = act.Search 'CurrentSelectionOrEmptyString' },

  -- --- Direct Pane Tiling & Management (no leader needed) ---
  { key = 'd', mods = 'ALT|SHIFT', action = wezterm.action_callback(smart_split) },
  { key = '|', mods = 'ALT|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '\\', mods = 'ALT|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '_', mods = 'ALT|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'ALT|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'w', mods = 'ALT|SHIFT', action = act.CloseCurrentPane { confirm = true } },
  { key = 't', mods = 'ALT|SHIFT', action = wezterm.action_callback(cycle_color_scheme) },

  -- --- Leader Pane Tiling & Switching (tmux-style, using Ctrl+\ leader) ---
  { key = '|', mods = 'LEADER', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '|', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'LEADER', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'd', mods = 'LEADER', action = wezterm.action_callback(smart_split) },

  { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },
  { key = 'LeftArrow', mods = 'LEADER', action = act.ActivatePaneDirection 'Left' },
  { key = 'DownArrow', mods = 'LEADER', action = act.ActivatePaneDirection 'Down' },
  { key = 'UpArrow', mods = 'LEADER', action = act.ActivatePaneDirection 'Up' },
  { key = 'RightArrow', mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },

  { key = 'p', mods = 'LEADER', action = act.PaneSelect { mode = 'Activate' } },
  { key = 's', mods = 'LEADER', action = act.PaneSelect { mode = 'SwapWithActive' } },
  { key = 'R', mods = 'LEADER|SHIFT', action = act.RotatePanes 'Clockwise' },
  { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
  { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane { confirm = true } },

  -- Persistent Resize Pane mode (Leader + r, then h/j/k/l or arrows; Esc/Enter/q exits)
  {
    key = 'r',
    mods = 'LEADER',
    action = act.ActivateKeyTable {
      name = 'resize_pane',
      one_shot = false,
    },
  },

  -- --- Tabs, Shells (PowerShell 7 & WSL Ubuntu) & Workspaces ---
  { key = 'u', mods = 'LEADER', action = act.SpawnTab { DomainName = 'WSL:Ubuntu' } },
  { key = 'U', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = { DomainName = 'WSL:Ubuntu' } } },
  { key = 'P', mods = 'LEADER|SHIFT', action = act.SpawnTab { DomainName = 'local' } },
  {
    key = 'L',
    mods = 'LEADER|SHIFT',
    action = act.ShowLauncherArgs { flags = 'FUZZY|LAUNCH_MENU_ITEMS|DOMAINS|TABS|WORKSPACES' },
  },
  {
    key = 'w',
    mods = 'LEADER',
    action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' },
  },
  {
    key = 'n',
    mods = 'LEADER',
    action = act.PromptInputLine {
      description = 'Enter name for new (or existing) workspace:',
      action = wezterm.action_callback(function(window, pane, line)
        if line and line ~= '' then
          window:perform_action(act.SwitchToWorkspace { name = line }, pane)
        end
      end),
    },
  },
  {
    key = ',',
    mods = 'LEADER',
    action = act.PromptInputLine {
      description = 'Enter new title for current tab:',
      action = wezterm.action_callback(function(window, _, line)
        if line then
          window:active_tab():set_title(line)
        end
      end),
    },
  },
  { key = 'Tab', mods = 'LEADER', action = act.ActivateLastTab },

  -- --- Theme, Copy Mode & Quick Select ---
  { key = 't', mods = 'LEADER', action = wezterm.action_callback(cycle_color_scheme) },
  { key = '[', mods = 'LEADER', action = act.ActivateCopyMode },
  { key = 'c', mods = 'LEADER', action = act.ActivateCopyMode },
  { key = 'f', mods = 'LEADER', action = act.QuickSelect },
}

config.key_tables = {
  resize_pane = {
    { key = 'LeftArrow', action = act.AdjustPaneSize { 'Left', 3 } },
    { key = 'h', action = act.AdjustPaneSize { 'Left', 3 } },
    { key = 'RightArrow', action = act.AdjustPaneSize { 'Right', 3 } },
    { key = 'l', action = act.AdjustPaneSize { 'Right', 3 } },
    { key = 'UpArrow', action = act.AdjustPaneSize { 'Up', 2 } },
    { key = 'k', action = act.AdjustPaneSize { 'Up', 2 } },
    { key = 'DownArrow', action = act.AdjustPaneSize { 'Down', 2 } },
    { key = 'j', action = act.AdjustPaneSize { 'Down', 2 } },
    { key = 'Escape', action = 'PopKeyTable' },
    { key = 'Enter', action = 'PopKeyTable' },
    { key = 'q', action = 'PopKeyTable' },
  },
}

-- -----------------------------------------------------------------------------
-- 7. Mouse Bindings (copyOnSelect disabled + Right-click copy/paste + Ctrl+Click URL)
-- -----------------------------------------------------------------------------
config.mouse_bindings = {
  -- Do not auto-copy to Clipboard on left-click release
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = act.DisableDefaultAssignment,
  },
  -- Right-click: copy selection if active, otherwise paste from clipboard
  {
    event = { Down = { streak = 1, button = 'Right' } },
    mods = 'NONE',
    action = wezterm.action_callback(function(window, pane)
      local sel = window:get_selection_text_for_pane(pane)
      if sel and sel ~= '' then
        window:perform_action(act.CopyTo 'Clipboard', pane)
        window:perform_action(act.ClearSelection, pane)
      else
        window:perform_action(act.PasteFrom 'Clipboard', pane)
      end
    end),
  },
  -- Ctrl+Click opens URLs cleanly
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'CTRL',
    action = act.OpenLinkAtMouseCursor,
  },
  {
    event = { Down = { streak = 1, button = 'Left' } },
    mods = 'CTRL',
    action = act.Nop,
  },
}

-- -----------------------------------------------------------------------------
-- 8. Quick Select Patterns (Alt+Shift+F or Leader+f)
--    Added ON TOP of WezTerm defaults (URLs, git SHAs, paths, IPs, UUIDs).
--    Uses Rust regex syntax; escape backslashes in Lua strings (e.g. '\\d').
-- -----------------------------------------------------------------------------
config.quick_select_patterns = {
  -- URLs (http/https including ports, paths, query strings, fragments)
  'https?://[^\\s"\'<>\\)\\]]+',
  -- Unix-style paths (absolute /..., home ~/..., relative ./..., ../...)
  '(?:~|\\.{1,2})?/[A-Za-z0-9._/@+-]+',
  -- Windows drive paths (e.g. C:\Users\gnuar\code\dotfiles)
  '[A-Za-z]:\\\\[A-Za-z0-9_.\\\\-]+',
  -- Standalone filenames with extension (e.g. wezterm.lua, README.md, settings.json)
  '\\b[A-Za-z0-9_.-]+\\.[A-Za-z0-9]{1,8}\\b',
  -- Semantic versions (e.g. v1.2.3, 2.4.1-rc1)
  '\\bv?\\d+\\.\\d+\\.\\d+(?:-[0-9A-Za-z.-]+)?\\b',
  -- Issue / ticket keys (e.g. PROJ-1234, GH-42)
  '\\b[A-Z]{2,10}-\\d{1,6}\\b',
  -- Kubernetes pod names with replicaset/pod hash suffix (e.g. api-7d9f6b8c4-x9k2p)
  '\\b[a-z0-9](?:[a-z0-9-]*[a-z0-9])?-[a-f0-9]{8,10}-[a-z0-9]{5}\\b',
  -- Localhost / loopback host:port (e.g. localhost:1313, 127.0.0.1:8080)
  '\\b(?:localhost|127\\.0\\.0\\.1):\\d{2,5}\\b',
  -- Email addresses
  '\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}\\b',

  -- --- Sample patterns you can uncomment or adapt ---
  -- Hex color codes (e.g. #33ff66):
  -- '#[0-9a-fA-F]{6}\\b',
  -- AWS ARNs:
  -- 'arn:aws:[a-z0-9-]+:[a-z0-9-]*:\\d{0,12}:[^\\s"\']+',
  -- Docker image:tag references:
  -- '\\b[a-z0-9._/-]+:[a-zA-Z0-9._-]+\\b',
}

return config
