vim.pack.add({
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim"
})

require("tiny-inline-diagnostic").setup({
    preset = "simple",
    options = {
	override_open_float = true,
	show_related = {
	    enabled = true,
	    max_count = 4
	},
	show_source = {
	    enabled = false,
	    if_many = true
	},
	overflow = {
	    mode = "wrap",
	    padding = 0
	}
    }
})
vim.diagnostic.config({virtual_text = false})