local fish_lsp = vim.fn.exepath('fish-lsp')
return {
  cmd = { fish_lsp ~= '' and fish_lsp or vim.env.HOME .. '/.local/share/pnpm/bin/fish-lsp', 'start' },
  filetypes = { 'fish' },
  root_markers = { 'config.fish', '.git' },
}
