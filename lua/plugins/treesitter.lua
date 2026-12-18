vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
})

require("nvim-treesitter").setup({
    install_dir = vim.fn.stdpath("data") .. "/site",
})

-- Rust parser only (pinned to tree-sitter-rust 77a3747 in nvim-treesitter)
require("nvim-treesitter").install({ "rust" })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "rust",
    callback = function()
        -- Parser may not exist yet on the very first (async) install
        pcall(vim.treesitter.start)
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})
