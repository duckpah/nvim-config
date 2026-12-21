vim.pack.add({
    {
	src = "https://github.com/nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
    }
})

local treesitter = require("nvim-treesitter")

treesitter.setup {
   install_dir = vim.fn.stdpath('data') .. '/site'
}

local configs = {
   require("plugins.treesitter.rust"),
   require("plugins.treesitter.lua"),
}

local langs = {}
local filetype_to_lang = {}
for _, config in ipairs(configs) do
   langs[#langs + 1] = config.lang
   for _, ft in ipairs(config.filetypes) do
      filetype_to_lang[ft] = config.lang
   end
end

local function enable(buf)
   local lang = filetype_to_lang[vim.bo[buf].filetype]
   if not lang then
      return false
   end
   if not vim.treesitter.highlighter.active[buf] then
      local ok = pcall(vim.treesitter.start, buf, lang)
      if not ok then
         return false
      end
   end
   vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
   return true
end

vim.api.nvim_create_autocmd("FileType", {
   pattern = vim.tbl_keys(filetype_to_lang),
   callback = function(args)
      enable(args.buf)
   end,
})

treesitter.install(langs):await(function(err)
   if err then
      return
   end
   vim.schedule(function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
         if vim.api.nvim_buf_is_valid(buf) and filetype_to_lang[vim.bo[buf].filetype] then
            enable(buf)
         end
      end
   end)
end)
