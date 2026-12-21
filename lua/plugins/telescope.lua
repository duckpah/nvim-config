vim.pack.add({
    { src = "https://github.com/nvim-telescope/telescope.nvim"},
    { src = "https://github.com/nvim-lua/plenary.nvim"}
})

require("telescope").setup({
    pickers = {
        find_files = { hidden = false },
        live_grep = { hidden = false },
    },
})
