vim.pack.add({
    {src = "https://github.com/nvim-mini/mini.pairs", version = "stable" }
})

require("mini.pairs").setup({
  modes = {
    insert = true,
    command = true,
    terminal = false,
  },

  skip_next = [=[[%w%%%'%[%"%.%`%$]]=],

  skip_ts = { "string" },

  skip_unbalanced = true,

  markdown = true,
})
