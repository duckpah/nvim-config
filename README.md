# My nvim config
## Some notes
- This branch contains plugins and configs that I used to use, or plugins and config that I tinker with or create. These plugins here can be used or not in my daily setup/workflow, so some will not be maintained.
- To avoid confliction, keymaps and configs are sometimes delete so if you just copy it here then it might not work as usual.

## plugins
1. nvim-treesitter, current config for rust (nvim has builtin treesitter for lua)
2. a small beautiful command line plugin with ui2
3. a small jump.nvim plugin inspired by flash.nvim
4. sanzo colorscheme (bone and ash, mute)
5. a small dashboard plugin
6. tiny-inline-diagnostic.nvim, a plugin for diagnostic with wrap around (auto break line)
7. a small indentation plugin (ripped out of snacks.nvim)
8. lsp for lua_ls, fish and rust-analyzer
9. lualine.nvim, a plugin for statusline with sanzo theme
10. nvim-autopairs
11. telescope.nvim
12. yazi, a small standalone plugin for yazi file manager

## keymap - **No keymaps are set for plugins, so do that on your own**
1. some fundamental link yanking/copying, cutting, splitting windows (nagivation, resizing), wrap line navigation 
2. a keymap for exiting close pair (designed for **nvim-autopairs**) without exiting insert mode "(ctrl+l)"

## options
1. disabling netrw (the old builtin neovim file navigater and explorer)
2. using fish shell for terminal in nvim
3. some fundamental options like number, relativenumber, shiftwidth, softtabstop, signcolumn, and enabling ui2
