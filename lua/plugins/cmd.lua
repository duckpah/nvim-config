local api = vim.api

local WIDTH_RATIO = 0.6
local ROW_RATIO = 0.2
local BORDER = "rounded"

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

local function apply()
  local ui = get_ui()
  local win = get_cmd_win(ui)
  if not win then
    return
  end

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

api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "cmd",
  callback = function()
    refresh()
    vim.schedule(refresh)
  end,
})

api.nvim_create_autocmd({ "CmdlineEnter", "VimResized", "TabEnter" }, {
  group = augroup,
  callback = function()
    refresh()
    vim.schedule(refresh)
  end,
})

api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    vim.schedule(refresh)
  end,
})

refresh()
