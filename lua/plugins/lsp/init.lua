vim.lsp.config["lua_ls"] = require("plugins.lsp.lua_ls")
vim.lsp.config["rust_analyzer"] = require("plugins.lsp.rust_analyzer")
vim.lsp.enable({ "lua_ls", "rust_analyzer" })
