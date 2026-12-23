# My neovim config

## Some notes
- This is my daily used neovim config, so things can be changed based on my workflow (and my tinkering habit).
- For a better/stagnant neovim config that contains all of my (previously) used plugins and configurations, please refer to the [Main branch]("https://github.com/duckpah/nvim-config/tree/main")
- Some of the plugins and configurations in the **Main branch** might conflict with each other so it's quite a barebone setup, you might have to set some keymaps and configurations yourself.
- Some of the plugins I use are builtin to Neovim, so it requires some external components or configurations (most of them installed through pacman - Arch Linux package manager).
    - Treesitter: tree-sitter-cli
    - Lsp: rust-analyzer, lua-language-server 

## Keymaps
- [Basic keymaps](lua/config/keymaps.lua#L5): yanking, restarting neovim, unhighlighting searches, deleting without yanking, creating new line without commenting.
- [Windows](lua/config/keymaps.lua#L20): creating, basic navigation, resizing.
- [Ctrl+l](lua/config/keymaps.lua#L32): exiting close pairs, go with nvim-autopairs

## Options/neovim configs
- [Basic options](lua/config/options.lua)
- [Undo Directory](lua/config/options.lua#L24)
- [Flashing animation when yank text](lua/config/options.lua#L18)

## Plugins
- [LSP](lua/plugins/lsp): lsp configurations (for rust and lua)
    - [init.lua](lua/plugins/lsp/init.lua): loading and enabling lsp configurations
    - [rust-analyzer](lua/plugins/lsp/rust_analyzer.lua): rust lsp configurations
    - [nixd](lua/plugins/lsp/nixd.lua): lsp for nix language (NixOS)
- [Treesitter](lua/plugins/treesitter): treesitter configurations (for rust and lua)
    - [init.lua](lua/plugins/treesitter/init.lua): enabling and configuring treesitter (installing languages' parser, loading parsers, auto-enabling parsers) 
    - [rust.lua](lua/plugins/treesitter/rust.lua): enabling rust
    - [lua.lua](lua/plugins/treesitter/lua.lua): enabling lua
- [nvim-autopairs](lua/plugins/autopairs.lua): configuring autopairs for better syntax-awareness (tuned for my workflow and programming languages)
- [colorscheme](lua/plugins/colorscheme.lua) [sanzo.nvim](https://github.com/duckpah/sanzo.nvim): my colorscheme
- [tiny-inline-diagnostic](lua/plugins/diag.lua): a small plugin with good wrap around for diagnostics
- [fzf-lua](lua/plugins/fzf.lua): configuring fzf-lua for file exploring and discovering (excluding directories and some basic keymaps)
- [flash.nvim](lua/plugins/flash.lua): flash.nvim for faster navigation (basic keymaps)
- [yazi](lua/plugins/yazi.lua): a small standalone plugin for yazi file manager, as inspired by this [reddit post](https://www.reddit.com/r/neovim/comments/1yntkwb/yazi_as_a_floating_file_picker_in_neovim/)
- [lazygit](lua/plugins/lazygit.lua): a small standalong plugin for lazygit, template imported from the yazi plugin

## Changelog
- Most changes are written [here](CHANGELOG.md)

## License
Don't have one. I will not be responsible for any uses of this github repo. Do whatever you want with it.
