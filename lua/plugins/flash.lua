vim.pack.add({
    "https://github.com/folke/flash.nvim"
})

local keymap = vim.keymap
local flash = require("flash")

keymap.set({"n", "x", "o"}, "s", function() flash.jump() end)
keymap.set("o", "r", function() flash.remote() end)
keymap.set({"x", "o"}, "R", function() flash.treesitter_search() end)
