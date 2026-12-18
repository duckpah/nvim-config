vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.signcolumn = "yes"

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.swapfile = false

-- Experimental ui2 (Neovim 0.13): replaces the builtin message/cmdline UI.
-- Expanded cmdline (below): up to 50% of the screen; <CR> after a typed
-- command moves the expanded output into the pager.
vim.o.messagesopt = vim.o.messagesopt .. ',maxheight:50,pager:<CR>'
require('vim._core.ui2').enable({
    msg = {
        -- Long output goes to the (scrollable, half-screen) pager. Output
        -- of a command typed interactively goes to the cmdline first,
        -- whatever its kind ('typed_cmd' wins over kind), expands there
        -- until the next keypress, and <CR> sends it to the pager.
        -- Search, completion and confirm prompts stay in the cmdline
        -- (ui2 shows the latter two in its dialog window above it).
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
