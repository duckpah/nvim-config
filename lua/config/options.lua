vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 2
vim.opt.signcolumn = "yes"
vim.opt.swapfile = false
vim.opt.scrolloff = 10
vim.opt.backup = false
vim.opt.autoread = true
vim.opt.autowrite = false
vim.opt.shell = "/usr/bin/fish"

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.api.nvim_create_autocmd("TextYankPost", {
   callback = function()
      vim.hl.hl_op()
   end
})

vim.opt.undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.opt.undofile = true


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
