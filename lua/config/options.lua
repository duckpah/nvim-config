vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.signcolumn = "yes"
vim.o.swapfile = false
vim.o.scrolloff = 10
vim.o.sidescrolloff = 8
vim.o.backup = false
vim.o.autoread = true
vim.o.autowrite = false
vim.o.shell = "/usr/bin/fish"

vim.o.ignorecase = true
vim.o.smartcase = true

vim.api.nvim_create_autocmd("TextYankPost", {
   callback = function()
      vim.hl.hl_op()
   end
})

vim.o.undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.o.undofile = true

