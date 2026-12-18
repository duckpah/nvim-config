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
	}
    }
})
vim.diagnostic.config({virtual_text = false})
