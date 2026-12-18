-- Minimal opening dashboard
-- Shows a centered logo + shortcuts when nvim starts with no file.

local M = {}

local logo = {
  " ███╗   ██╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
  " ████╗  ██║██╔═══██╗██║   ██║██║████╗ ████║",
  " ██╔██╗ ██║██║   ██║██║   ██║██║██╔████╔██║",
  " ██║╚██╗██║██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
  " ██║ ╚████║╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
  " ╚═╝  ╚═══╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}

-- Used when the window is too narrow for the full logo.
local small_logo = { "  N E O V I M  " }

-- `f` searches $HOME + the whole config dir (~/.config); `c` searches only
-- ~/.config. `hidden = false` keeps other dot-dirs out, while ~/.config as
-- an explicit root is still listed. Fresh opts per call (telescope mutates
-- the table it is given), and `cwd` is set explicitly so results don't
-- depend on where nvim was launched from.
local home_dir = vim.env.HOME or vim.fn.expand("~")
local config_root = vim.fn.fnamemodify(vim.fn.stdpath("config"), ":h")
local function find_opts()
  return { cwd = home_dir, search_dirs = { home_dir, config_root }, hidden = false }
end
local function config_opts()
  return { cwd = config_root, search_dirs = { config_root }, hidden = false }
end

local shortcuts = {
  { key = "f", desc = "Find file" },
  { key = "r", desc = "Recent files" },
  { key = "n", desc = "New file" },
  { key = "c", desc = "Config" },
  { key = "q", desc = "Quit" },
}

local augroup = vim.api.nvim_create_augroup("Dashboard", { clear = true })
local ns = vim.api.nvim_create_namespace("dashboard")

local function greeting()
  local hour = tonumber(os.date("%H")) or 12
  local name = vim.env.USER or vim.env.USERNAME or "there"
  name = name:match("^%s*(.-)%s*$") or "there"
  local msg
  if hour < 5 then
    msg = "Burning the midnight oil, "
  elseif hour < 12 then
    msg = "Good morning, "
  elseif hour < 18 then
    msg = "Good afternoon, "
  else
    msg = "Good evening, "
  end
  return msg .. name .. "  ·  " .. os.date("%A, %d %B %Y")
end

local function recent_files(n)
  local seen, out = {}, {}
  local limit = n or 8
  for _, file in ipairs(vim.v.oldfiles or {}) do
    if #out >= limit then
      break
    end
    if vim.fn.filereadable(file) == 1 and not seen[file] then
      seen[file] = true
      out[#out + 1] = file
    end
  end
  return out
end

local function telescope_builtin()
  local ok, builtin = pcall(require, "telescope.builtin")
  if ok then
    return builtin
  end
end

local actions = {
  f = function()
    local builtin = telescope_builtin()
    if builtin then
      builtin.find_files(find_opts())
    else
      vim.cmd("browse oldfiles")
    end
  end,
  r = function()
    local builtin = telescope_builtin()
    if builtin then
      builtin.oldfiles({ only_cwd = false })
      return
    end
    local files = recent_files()
    if #files == 0 then
      vim.notify("No recent files", vim.log.levels.INFO)
      return
    end
    vim.ui.select(files, { prompt = "Recent files", format_item = function(f)
      return vim.fn.fnamemodify(f, ":~:.")
    end }, function(choice)
      if choice then
        vim.cmd("edit " .. vim.fn.fnameescape(choice))
      end
    end)
  end,
  c = function()
    local builtin = telescope_builtin()
    if builtin then
      builtin.find_files(config_opts())
    else
      vim.cmd("Ex " .. vim.fn.fnameescape(config_root))
    end
  end,
  n = function()
    vim.cmd("enew")
  end,
  q = function()
    vim.cmd("qa")
  end,
}

local function dashboard_win(buf)
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
      return win
    end
  end
end

local function max_width(lines)
  local width = 0
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  return width
end

local function fit(text, width)
  if vim.fn.strdisplaywidth(text) <= width then
    return text
  end
  if width <= 1 then
    return "…"
  end
  local out, used = "", 0
  for i = 1, vim.fn.strchars(text) do
    local ch = vim.fn.strcharpart(text, i - 1, 1)
    local w = vim.fn.strdisplaywidth(ch)
    if used + w > width - 1 then
      break
    end
    out, used = out .. ch, used + w
  end
  return out .. "…"
end

local function render(buf)
  local win = dashboard_win(buf) or vim.api.nvim_get_current_win()
  local width = vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_width(win) or vim.o.columns
  local height = vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_height(win) or vim.o.lines
  -- screen offset of the window; centering on vim.o.columns/lines (not just
  -- the window) puts the block in the exact middle of the screen, whereas
  -- the window alone excludes the status/command lines at the bottom
  local win_row, win_col = 0, 0
  if vim.api.nvim_win_is_valid(win) then
    local pos = vim.api.nvim_win_get_position(win)
    win_row, win_col = pos[1], pos[2]
  end

  local art = logo
  if width < max_width(logo) then
    art = small_logo
  end

  local lines, highlights = {}, {}

  local function append(text, hl)
    lines[#lines + 1] = text
    if hl then
      highlights[#highlights + 1] = { line = #lines - 1, hl = hl }
    end
  end

  local function center(text, hl)
    local text_w = vim.fn.strdisplaywidth(text)
    local pad = math.floor((width - text_w) / 2)
    -- exact screen center when it falls inside this window; the dashboard
    -- window has no number/sign gutter, so text starts at win_col.
    -- Fall back to centering in the window (e.g. in a split).
    local screen_pad = math.floor((vim.o.columns - text_w) / 2) - win_col
    if screen_pad >= 0 and screen_pad + text_w <= width then
      pad = screen_pad
    end
    pad = math.max(0, pad)
    append(string.rep(" ", pad) .. text, hl)
    return pad
  end

  -- vertically center the whole block:
  -- logo + blank + greeting + blank + shortcuts
  local content_height = #art + 3 + #shortcuts
  local top_pad = math.floor((height - content_height) / 2)
  local screen_top_pad = math.floor((vim.o.lines - content_height) / 2) - win_row
  if screen_top_pad >= 0 and screen_top_pad + content_height <= height then
    top_pad = screen_top_pad
  end
  top_pad = math.max(0, top_pad)
  for _ = 1, top_pad do
    append("")
  end
  for _, row in ipairs(art) do
    center(row, "DashboardLogo")
  end
  append("")
  center(fit(greeting(), math.max(1, width - 2)), "DashboardGreeting")
  append("")

  for _, s in ipairs(shortcuts) do
    local text = string.format("  %-4s %-16s", s.key, s.desc)
    local pad = center(text)
    -- highlight just the key (extmark columns are byte based, not display based)
    local key_start = string.find(text, s.key, 1, true) or 3
    highlights[#highlights + 1] = {
      line = #lines - 1,
      col = pad + key_start - 1,
      len = #s.key,
      hl = "DashboardKey",
    }
  end

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, h in ipairs(highlights) do
    local start_col = h.col or 0
    local end_col = h.col and (h.col + h.len) or #lines[h.line + 1]
    vim.api.nvim_buf_set_extmark(buf, ns, h.line, start_col, {
      end_col = end_col,
      hl_group = h.hl,
    })
  end

  -- keep the cursor at the top of the dashboard, in its own window
  if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
    vim.api.nvim_win_set_cursor(win, { 1, 0 })
  end
end

local dimmed_wins = {}
local saved_win_opts

-- Hide the cursorline and every gutter column (line numbers, sign/fold/
-- status columns) in dashboard windows. Centering is computed from the
-- window width, but those columns sit before the text, so leaving them on
-- shifts the whole block right by their combined width.
local function dim_dashboard(win)
  if not vim.api.nvim_win_is_valid(win) or dimmed_wins[win] ~= nil then
    return
  end
  -- a split inherits the already-dimmed values, so capture the real settings once
  if saved_win_opts == nil then
    saved_win_opts = {
      cursorline = vim.wo[win].cursorline,
      number = vim.wo[win].number,
      relativenumber = vim.wo[win].relativenumber,
      signcolumn = vim.wo[win].signcolumn,
      foldcolumn = vim.wo[win].foldcolumn,
      statuscolumn = vim.wo[win].statuscolumn,
    }
  end
  dimmed_wins[win] = true
  vim.wo[win].cursorline = false
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].statuscolumn = ""
end

local function apply_saved_win_opts(win)
  vim.wo[win].cursorline = saved_win_opts.cursorline
  vim.wo[win].number = saved_win_opts.number
  vim.wo[win].relativenumber = saved_win_opts.relativenumber
  vim.wo[win].signcolumn = saved_win_opts.signcolumn
  vim.wo[win].foldcolumn = saved_win_opts.foldcolumn
  vim.wo[win].statuscolumn = saved_win_opts.statuscolumn
end

-- whether a window currently has the exact option values dim_dashboard sets;
-- a split made from a dashboard window inherits them even if never tracked
local function is_dimmed(win)
  return not vim.wo[win].cursorline
    and not vim.wo[win].number
    and not vim.wo[win].relativenumber
    and vim.wo[win].signcolumn == "no"
end

-- give one window its real options back, e.g. when it stops showing the
-- dashboard and displays a file instead (also while a dashboard is still
-- open in another window). Other dimmed windows stay dimmed.
local function restore_dashboard_window(win)
  if not vim.api.nvim_win_is_valid(win) or not saved_win_opts then
    return
  end
  if dimmed_wins[win] == nil and not is_dimmed(win) then
    return
  end
  apply_saved_win_opts(win)
  dimmed_wins[win] = nil
  if next(dimmed_wins) == nil then
    saved_win_opts = nil
  end
end

local function restore_dashboard_windows()
  if saved_win_opts then
    for win in pairs(dimmed_wins) do
      if vim.api.nvim_win_is_valid(win) then
        apply_saved_win_opts(win)
      end
      dimmed_wins[win] = nil
    end
    -- sweep up split windows that inherited the dimmed options without
    -- ever being tracked, but only ones now showing a normal buffer
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "dashboard" and is_dimmed(win) then
        apply_saved_win_opts(win)
      end
    end
  end
  saved_win_opts = nil
end

local saved_laststatus

local function hide_statusline()
  if saved_laststatus == nil then
    saved_laststatus = vim.o.laststatus
  end
  vim.o.laststatus = 0
end

local function restore_statusline()
  if saved_laststatus == nil then
    return
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "dashboard" then
      return
    end
  end
  vim.o.laststatus = saved_laststatus
  saved_laststatus = nil
end

function M.open()
  -- focus an already visible dashboard instead of stacking another one
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) and vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dashboard" then
      vim.api.nvim_set_current_win(win)
      dim_dashboard(win)
      return
    end
  end

  local starter = vim.api.nvim_get_current_buf()
  local remove_starter = vim.fn.bufname(starter) == ""
    and vim.bo[starter].buftype == ""
    and not vim.bo[starter].modified
    and vim.api.nvim_buf_line_count(starter) == 1
    and vim.api.nvim_buf_get_lines(starter, 0, 1, false)[1] == ""

  local win = vim.api.nvim_get_current_win()
  dim_dashboard(win)

  -- scratch buffer
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "dashboard"

  hide_statusline()
  render(buf)

  -- drop the empty [No Name] buffer nvim started with
  if remove_starter and starter ~= buf and vim.api.nvim_buf_is_valid(starter) then
    vim.api.nvim_buf_delete(starter, { force = true })
  end

  -- buffer-local keys
  local opts = { buffer = buf, silent = true, nowait = true }
  vim.keymap.set("n", "q", actions.q, opts)
  vim.keymap.set("n", "<Esc>", actions.q, opts)
  for _, s in ipairs(shortcuts) do
    if actions[s.key] and s.key ~= "q" then
      vim.keymap.set("n", s.key, actions[s.key], opts)
    end
  end

  -- restore the saved window options when the dashboard goes away
  vim.api.nvim_create_autocmd("BufUnload", {
    buffer = buf,
    once = true,
    callback = restore_dashboard_windows,
  })
end

function M.setup()
  -- colors adapt to the current colorscheme
  vim.api.nvim_set_hl(0, "DashboardLogo", { default = true, link = "DashboardGreeting" })
  vim.api.nvim_set_hl(0, "DashboardGreeting", { default = true, link = "Title" })
  vim.api.nvim_set_hl(0, "DashboardKey", { default = true, link = "@keyword" })

  -- re-center on resize, window changes, or when returning to the dashboard;
  -- a window that stops showing the dashboard (opened file, or a split
  -- inheriting the dimmed options) gets its number/sign options back
  vim.api.nvim_create_autocmd({ "VimResized", "WinResized", "WinNew", "BufEnter" }, {
    group = augroup,
    callback = function(ev)
      if vim.bo.filetype == "dashboard" then
        dim_dashboard(vim.api.nvim_get_current_win())
        render(vim.api.nvim_get_current_buf())
      elseif (ev.event == "BufEnter" or ev.event == "WinNew") and vim.bo.buftype == "" then
        restore_dashboard_window(vim.api.nvim_get_current_win())
      end
    end,
  })

  -- restore the statusline once no dashboard buffers are left
  vim.api.nvim_create_autocmd({ "BufUnload", "BufWipeout" }, {
    group = augroup,
    callback = function()
      vim.schedule(restore_statusline)
    end,
  })

  vim.api.nvim_create_user_command("Dashboard", function()
    M.open()
  end, { desc = "Open the dashboard" })

  vim.api.nvim_create_autocmd("VimEnter", {
    group = augroup,
    callback = function()
      -- only take over a genuinely empty, unnamed buffer; checking the cursor
      -- position here is fragile because col(".") can be 0 at startup
      local buf = vim.api.nvim_get_current_buf()
      local empty = vim.fn.argc() == 0
        and vim.fn.bufname(buf) == ""
        and vim.bo[buf].buftype == ""
        and vim.api.nvim_buf_line_count(buf) == 1
        and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
      if empty then
        vim.schedule(M.open)
      end
    end,
  })
end

M.setup()

return M
