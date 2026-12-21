vim.pack.add({
    "https://github.com/ibhagwan/fzf-lua",
})

local fzf = require("fzf-lua")

-- excluding find directories
local excluded_dirs = { "tor-browser", ".cache", ".pki", ".steam", ".cargo", "Pictures", ".local", "Videos", ".config/librewolf" }

local function flags(fmt)
    return table.concat(vim.tbl_map(function(d) return fmt:format(d) end, excluded_dirs), " ")
end

local fd_exclude    = flags("--exclude %s")
local rg_exclude    = flags('-g "!%s"')
local find_exclude  = flags([[ \! -path '*/%s/*']])
local grep_exclude  = flags("--exclude-dir=%s")

fzf.setup({
    fzf_colors = true,
    files = {
         fd_opts   = "--color=never --type f --type l --exclude .git --exclude .jj " .. fd_exclude,
        rg_opts   = '--color=never --files -g "!.git" -g "!.jj" ' .. rg_exclude,
        find_opts = [[-type f \! -path '*/.git/*' \! -path '*/.jj/*']] .. find_exclude,
    },
    grep = {
        rg_opts   = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 "
            .. rg_exclude .. " -e",
        grep_opts = "--perl-regexp --binary-files=without-match --line-number --recursive --color=always "
            .. grep_exclude .. " -e",
    },
})

vim.keymap.set("n", "<leader>ff", fzf.files)
vim.keymap.set("n", "<leader>fg", fzf.grep)
