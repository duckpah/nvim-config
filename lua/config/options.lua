vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.signcolumn = "yes"
vim.o.swapfile = false
vim.o.scrolloff = 10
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


vim.o.messagesopt = vim.o.messagesopt .. ',maxheight:50,pager:<CR>'
require('vim._core.ui2').enable({
    msg = {
        targets = {
            default = 'cmd',
            typed_cmd = 'cmd',
            emsg = 'pager',
            echoerr = 'pager',
            lua_error = 'pager',
            rpc_error = 'pager',
            list_cmd = 'pager',
            verbose = 'pager',
            shell_cmd = 'pager',
            shell_out = 'pager',
            shell_err = 'pager',
            shell_ret = 'pager',
            progress = 'pager',
            search_cmd = 'cmd',
            search_count = 'cmd',
            completion = 'cmd',
            wildlist = 'cmd',
            confirm = 'cmd',
        },
        pager = { height = 0.5 },
        dialog = { height = 0.5 },
    },
})
