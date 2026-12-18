vim.pack.add({
    { src = "https://github.com/nvim-telescope/telescope.nvim"},
    { src = "https://github.com/nvim-lua/plenary.nvim"}
})

local home = vim.env.HOME or vim.fn.expand("~")
-- Whole config dir (~/.config), i.e. the parent of stdpath("config").
local config_root = vim.fn.fnamemodify(vim.fn.stdpath("config"), ":h")

-- Fresh opts per call: telescope mutates the table it is given
-- (cwd, entry_maker, ...), so a shared table leaks state between pickers.
-- `hidden = false` keeps other dot-dirs out, but the config root is passed
-- as an explicit search dir, so its (non-hidden) files are still listed
-- even though a plain $HOME scan would skip the hidden .config dir.
local function home_opts()
    return { cwd = home, search_dirs = { home, config_root }, hidden = false }
end
local function config_opts()
    return { cwd = config_root, search_dirs = { config_root }, hidden = false }
end

-- NOTE: no `search_dirs` in picker defaults here. Telescope fills missing
-- opts from these defaults, so a search_dirs default would leak the home
-- scan into cwd-only pickers (e.g. the dashboard's Config shortcut).
require("telescope").setup({
    pickers = {
        find_files = { hidden = false },
        live_grep = { hidden = false },
    },
})

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', function() builtin.find_files(home_opts()) end, { desc = 'Telescope find files (home + config)' })
vim.keymap.set('n', '<leader>fc', function() builtin.find_files(config_opts()) end, { desc = 'Telescope find config files' })
vim.keymap.set('n', '<leader>fg', function() builtin.live_grep(home_opts()) end, { desc = 'Telescope live grep (home + config)' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
