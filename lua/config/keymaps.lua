vim.g.mapleader = " "
vim.g.localmapleader = " "
local keymap = vim.keymap


-- basic keymaps
keymap.set({"n", "v", "x"}, "<leader>y", '"+y' )
keymap.set({"n", "v", "x"}, "<leader>d", '"+d' )
keymap.set("n", "<leader>r", ":restart<CR>" )
keymap.set("n", "<leader>c", ":nohlsearch<CR>" )
keymap.set({"n", "v"}, "<leader>x", '"_d', {desc = "Delete without yanking"})

-- window
keymap.set("n", "<leader>sv", ":split<CR>" )
keymap.set("n", "<leader>sh", ":vsplit<CR>" )

-- window resize
keymap.set("n", "<C-Up>", ":resize +2<CR>", {desc = "Increase window height"} )
keymap.set("n", "<C-Down>", ":resize -2<CR>", {desc = "Decrease window height"} )
keymap.set("n", "<C-Left>", ":vertical resize -2<CR>", {desc = "Decrease window width"} )
keymap.set("n", "<C-Right>", ":vertical resize +2<CR>", {desc = "Increase window width"} )

-- window navigation
keymap.set("n", "<C-h>", "<C-w>h", {desc = "Move to left window"})
keymap.set("n", "<C-l>", "<C-w>l", {desc = "Move to right window"})
keymap.set("n", "<C-j>", "<C-w>j", {desc = "Move to bottom window"})
keymap.set("n", "<C-k>", "<C-w>k", {desc = "Move to top window"})

-- wrap line navigation
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })


-- exit close pair
keymap.set("i", "<C-l>", function()
  local closers = { ")", "]", "}", ">", "'", '"', "`", "," }
  local line = vim.api.nvim_get_current_line()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local after = line:sub(col + 1, -1)
  local closer_col = #after + 1
  local closer_i = nil
  for i, closer in ipairs(closers) do
    local cur_index, _ = after:find(closer)
    if cur_index and (cur_index < closer_col) then
      closer_col = cur_index
      closer_i = i
    end
  end
  if closer_i then
    vim.api.nvim_win_set_cursor(0, { row, col + closer_col })
  else
    vim.api.nvim_win_set_cursor(0, { row, col + 1 })
  end
end, { desc = "move over a closing element" })
