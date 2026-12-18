-- Floating command line on top of ui2's "cmd" window.
--
-- ui2 owns the cmdline buffer/window (filetype "cmd") and recreates or
-- repositions it internally -- full width, anchored to 'laststatus' at the
-- bottom. While a command is being typed, this plugin places that window
-- in a floating box: centered left-to-right, 20% down from the top of the
-- editor, 60% wide, with a rounded border. Height is left to ui2 (it grows
-- for wrapped commands); we preserve whatever it set.
--
-- Output of a typed command is a different state of the same window: ui2
-- "expands" it over the bottom of the screen (full width, up to
-- 'messagesopt' maxheight) until the next keypress, and <CR> moves it into
-- the pager. That bottom geometry is deliberately left alone (see
-- bottom() below); only the active cmdline floats. The dialog window
-- (completion list, confirm/input prompts, messages displaced by a new
-- cmdline) is anchored just above the floating box instead of the bottom.

local api = vim.api

local WIDTH_RATIO = 0.6
local ROW_RATIO = 0.2
local BORDER = "rounded"

-- ui2's "cmd" window is normally hidden when idle; the floating box is only
-- shown while the cmdline is active, so nothing sits at the bottom of the
-- screen drawing the eye when idle.
do
  local ok, ui = pcall(require, "vim._core.ui2")
  if ok and ui.msg then
    vim.o.cmdheight = 0
  end
end

local augroup = api.nvim_create_augroup("CmdFloat", { clear = true })

local function get_ui()
  local ok, ui = pcall(require, "vim._core.ui2")
  if not ok or not ui.wins then
    return nil
  end
  return ui
end

local function valid_win(win)
  return type(win) == "number" and win > 0 and api.nvim_win_is_valid(win)
end

local function get_cmd_win(ui)
  return ui and valid_win(ui.wins.cmd) and ui.wins.cmd or nil
end

local function has_border(cfg)
  return cfg.border ~= nil and cfg.border ~= "none" and 1 or 0
end

-- Place the active cmdline in a floating box.
local function apply()
  local ui = get_ui()
  local win = get_cmd_win(ui)
  if not win then
    return
  end

  -- Expanded typed output stays at the bottom. set_pos('cmd') arms
  -- ui.msg.cmd_on_key while the expanded cmdline waits for the next key;
  -- that (not cmd.expand, which same-target expansion never sets) is the
  -- marker. This also stops the CmdlineEnter-scheduled apply, which runs
  -- only after the cmdline closes, from floating the expansion.
  if ui.msg and ui.msg.cmd_on_key and vim.fn.getcmdtype() == "" then
    return
  end

  local cfg = api.nvim_win_get_config(win)
  local cols, lines = vim.o.columns, vim.o.lines
  local border = BORDER ~= "none" and 1 or 0
  local outer_w, outer_h = border * 2, border * 2

  local width = math.max(1, math.min(cols - outer_w, math.floor(cols * WIDTH_RATIO)))
  local height = math.max(1, math.min(cfg.height or 1, lines - outer_h))
  -- 20% from the top; keep the whole box (border included) on screen.
  local row = math.max(0, math.min(math.floor(lines * ROW_RATIO), lines - height - outer_h))
  local col = math.max(0, math.floor((cols - width - outer_w) / 2))

  api.nvim_win_set_config(win, {
    relative = "editor",
    anchor = "NW",
    row = row,
    col = col,
    width = width,
    height = height,
    border = BORDER,
  })
end

-- Restore ui2's bottom geometry for an expanded cmdline. set_pos('cmd')
-- only resets relative/col/row/height, so width/anchor/border from the
-- floating box would otherwise leak into the expansion.
local function bottom()
  local ui = get_ui()
  local win = get_cmd_win(ui)
  if not win then
    return
  end
  local cfg = api.nvim_win_get_config(win)
  api.nvim_win_set_config(win, {
    relative = "laststatus",
    anchor = "NW",
    row = 1,
    col = 0,
    width = 10000,
    height = math.max(1, cfg.height or 1),
    border = "none",
  })
end

-- Anchor the dialog window (wildlist/completions, confirm prompts) just
-- above the floating cmdline box, aligned with its content, instead of at
-- the bottom of the screen where ui2 would put it.
local function anchor_dialog()
  local ui = get_ui()
  local cmd = get_cmd_win(ui)
  local dialog = ui and ui.wins.dialog
  if not cmd or not valid_win(dialog) then
    return
  end
  local dcfg = api.nvim_win_get_config(dialog)
  if dcfg.hide then
    return
  end
  local ccfg = api.nvim_win_get_config(cmd)
  local dheight = math.max(1, dcfg.height or 1)
  local cmd_border = has_border(ccfg)
  local dialog_border = has_border(dcfg)
  api.nvim_win_set_config(dialog, {
    relative = "editor",
    anchor = "NW",
    row = math.max(0, (ccfg.row or 0) - dheight - dialog_border),
    col = math.max(0, (ccfg.col or 0) + cmd_border - dialog_border),
    width = ccfg.width or dcfg.width,
    height = dheight,
  })
end

-- ui2's msg.set_pos() resets the cmd window to the bottom (relative to
-- 'laststatus', full width) whenever it expands/messages there. Wrap it:
-- an explicit set_pos('cmd') is ui2 expanding typed output, which stays at
-- the bottom; every other call gets the floating geometry re-applied.
-- Other ui2 paths (cmdline_show/hide, OptionSet cmdheight, ...) only set
-- height/hide and preserve the rest.
local function wrap_set_pos()
  local ui = get_ui()
  if not ui or not (ui.msg and ui.msg.set_pos) or ui.msg._cmd_float_wrapped then
    return
  end
  local orig = ui.msg.set_pos
  ui.msg.set_pos = function(tgt, ...)
    local result = orig(tgt, ...)
    if tgt == "cmd" then
      bottom()
    else
      apply()
      anchor_dialog()
    end
    return result
  end
  ui.msg._cmd_float_wrapped = true
end

local function refresh()
  wrap_set_pos()
  apply()
  anchor_dialog()
end

-- FileType "cmd" fires when ui2 (re)creates the cmd window (startup,
-- after an expanded cmdline closes, on tab change, ...): relocate it.
api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "cmd",
  callback = function()
    refresh()
    -- Also float it once any in-progress expansion dismissal finishes
    -- (apply() skips while an expanded cmdline is awaiting a key).
    vim.schedule(refresh)
  end,
})

-- Entering the cmdline (also covers search/prompt cmdlines) and resizes:
-- re-center/re-size. Scheduled as well, in case ui2 draws the cmdline
-- after this autocmd runs.
api.nvim_create_autocmd({ "CmdlineEnter", "VimResized", "TabEnter" }, {
  group = augroup,
  callback = function()
    refresh()
    vim.schedule(refresh)
  end,
})

-- Initial window is created around VimEnter by ui2; float it right away.
api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    vim.schedule(refresh)
  end,
})

refresh()
