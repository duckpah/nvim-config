vim.pack.add({
   "https://github.com/rachartier/tiny-inline-diagnostic.nvim"
})

require("tiny-inline-diagnostic").setup({
   preset = "simple",
   options = {
      show_source = {
	 enabled = false,
	 if_many = true,
      },
      overflow = {
	 mode = "wrap",
	 padding = 0,
      },
   },
})
