vim.lsp.config["lua_ls"] = require("plugins.lsp.lua_ls")
vim.lsp.config["rust_analyzer"] = require("plugins.lsp.rust_analyzer")
vim.lsp.config["fish_lsp"] = require("plugins.lsp.fish_lsp")
vim.lsp.enable({ "lua_ls", "rust_analyzer", "fish_lsp" })
