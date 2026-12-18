local fn = vim.fn
local api = vim.api

local M = {}
local NS = api.nvim_create_namespace('jump')
local CR = api.nvim_replace_termcodes('<Cr>', true, true, true)
local BS = api.nvim_replace_termcodes('<Bs>', true, true, true)
local CTRL_H = api.nvim_replace_termcodes('<C-h>', true, true, true)
local ESC = api.nvim_replace_termcodes('<Esc>', true, true, true)
local LABELS = {}
local CONFIG = {
  -- The labels that may be used, in order of their preference.
  labels = 'fdsaghjklrewqtyuiopvcxzbnm',

  -- The highlight group to use for match highlights.
  search = 'FlashMatch',

  -- The highlight group to use for the match <CR> would jump to.
  current = 'FlashCurrent',

  -- The highlight group to use for labels.
  label = 'FlashLabel',

  -- The highlight group used to dim everything that is not a match.
  backdrop = 'FlashBackdrop',

  -- Set to false to disable the backdrop.
  dim = true,

  -- The extmark priority used for highlights.
  priority = 200,
}

-- Most of these groups mirror flash.nvim's defaults, so the plugin works even
-- when flash.nvim is not installed. `default = true` keeps any user definitions.
local function setup_highlights()
  local links = {
    FlashMatch = 'Search',
    FlashCurrent = 'IncSearch',
    FlashBackdrop = 'Comment',
  }

  for group, link in pairs(links) do
    api.nvim_set_hl(0, group, { link = link, default = true })
  end

  -- Don't link labels to `Substitute`: on many colorschemes (including sanzo)
  -- it resolves to `Search`, which makes the labels blend into the matches.
  -- Use sanzo's dusty rose (`role_ret`, #cc9a98) on its bg (#2b2a2a) instead:
  -- in-palette but well separated from the sage Search (#a8bcac) used for
  -- matches and the tan IncSearch (#dcbd93) used for the current match.
  api.nvim_set_hl(0, 'FlashLabel', {
    fg = '#2b2a2a',
    bg = '#cc9a98',
    bold = true,
    default = true,
  })
end

setup_highlights()

api.nvim_create_autocmd('ColorScheme', {
  group = api.nvim_create_augroup('jump_highlights', { clear = true }),
  callback = setup_highlights,
})

local function search(pattern, lines, start_line, matches)
  local lower = pattern == pattern:lower()

  for idx, line in ipairs(lines) do
    local lnum = start_line + idx - 1
    local line = lower and line:lower() or line

    if #line > 0 then
      local col = 1

      while true do
        local start, stop = line:find(pattern, col, true)

        if not start then
          break
        end

        col = stop + 1
        table.insert(matches, {
          line = lnum - 1,
          start_col = start - 1,
          end_col = stop,
          line_index = idx,
        })
      end
    end
  end
end

local function available_labels(lines, matches)
  local avail = {}

  for _, char in ipairs(LABELS) do
    avail[char] = true
  end

  -- Disable all the labels that conflict with any of the characters that may be
  -- matched by the next input.
  for _, match in ipairs(matches) do
    local next_col = match.end_col + 1
    local next_char = lines[match.line_index]:sub(next_col, next_col):lower()

    avail[next_char] = false
  end

  return avail
end

local function label_matches(matches, avail, active)
  for _, match in ipairs(matches) do
    for _, char in ipairs(LABELS) do
      if avail[char] then
        match.label = char
        avail[char] = false
        active[char] = { match.line + 1, match.start_col }
        break
      end
    end
  end
end

local function render(buf, top, lines, matches)
  api.nvim_buf_clear_namespace(buf, NS, 0, -1)

  if #matches == 0 then
    return
  end

  -- The first labeled match is the one <CR> jumps to.
  local target
  for _, match in ipairs(matches) do
    if match.label then
      target = match
      break
    end
  end

  -- Dim everything except the matches with a backdrop, like flash.nvim does.
  if CONFIG.dim then
    local last_row = api.nvim_buf_line_count(buf) - 1

    for idx, line in ipairs(lines) do
      local row = top + idx - 2
      local is_last = row >= last_row

      -- A backdrop is created for each line because of the way extmark
      -- priority rendering works.
      api.nvim_buf_set_extmark(buf, NS, row, 0, {
        end_row = is_last and row or row + 1,
        end_col = is_last and #line or 0,
        hl_eol = true,
        hl_group = CONFIG.backdrop,
        priority = CONFIG.priority,
        strict = false,
      })
    end
  end

  for _, match in ipairs(matches) do
    api.nvim_buf_set_extmark(buf, NS, match.line, match.start_col, {
      end_row = match.line,
      end_col = match.end_col,
      hl_group = match == target and CONFIG.current or CONFIG.search,
      priority = CONFIG.priority + 1,
      strict = false,
    })
  end

  for _, match in ipairs(matches) do
    if match.label then
      api.nvim_buf_set_extmark(buf, NS, match.line, match.end_col, {
        virt_text = { { match.label, CONFIG.label } },
        virt_text_pos = 'overlay',
        priority = CONFIG.priority + 2,
        strict = false,
      })
    end
  end
end

function M.start()
  local win = api.nvim_get_current_win()
  local buf = api.nvim_win_get_buf(win)
  local info = fn.getwininfo(win)[1]
  local top = info.topline
  local bot = info.botline
  local lines = api.nvim_buf_get_lines(buf, top - 1, bot, true)
  local chars = ''
  local matches = {}
  local active = {}

  while true do
    api.nvim_echo({ { '/' .. chars, '' } }, false, {})

    local char = fn.getcharstr(-1)
    local jump_to = active[char]

    if char == ESC then
      break
    elseif char == CR then
      for _, char in ipairs(LABELS) do
        jump_to = active[char]

        if jump_to then
          break
        end
      end

      if jump_to then
        vim.cmd("normal! m'")
        api.nvim_win_set_cursor(win, jump_to)
      end

      break
    elseif char == BS or char == CTRL_H then
      chars = chars:sub(1, #chars - 1)
    elseif jump_to then
      vim.cmd("normal! m'")
      api.nvim_win_set_cursor(win, jump_to)
      break
    else
      chars = chars .. char
    end

    matches = {}
    active = {}

    if #chars > 0 then
      search(chars, lines, top, matches)

      local avail = available_labels(lines, matches)
      label_matches(matches, avail, active)
    end

    render(buf, top, lines, matches)
    vim.cmd.redraw()
  end

  api.nvim_buf_clear_namespace(buf, NS, 0, -1)
  api.nvim_echo({ { '', '' } }, false, {})
  vim.cmd.redraw()
end

function M.setup(opts)
  if opts then
    CONFIG = vim.tbl_extend('force', CONFIG, opts)
  end

  LABELS = fn.split(CONFIG.labels, '\\zs')
end

M.setup()

vim.keymap.set({ 'n', 'x', 'o' }, 'f', function()
  M.start()
end)

return M
