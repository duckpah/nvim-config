-- disable legacy netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- configs
require("config.options")
require("config.keymaps")

-- plugins
require("plugins.dashboard")
require("plugins.colorscheme")
require("plugins.cmd")
require("plugins.indent")
require("plugins.jump")
require("plugins.autopairs")
require("plugins.lsp")
require("plugins.telescope")
require("plugins.fzf")
require("plugins.lualine")
require("plugins.diag")
require("plugins.treesitter")

-- terminal shell
vim.o.shell = "/usr/bin/fish"
