vim.pack.add({
    'https://github.com/nvim-lualine/lualine.nvim'
})

local ok, palette = pcall(require, 'sanzo.palette')
local p = vim.tbl_deep_extend('force', {
    bg = '#2B2A2A',
    sel = '#404040',
    fg = '#e8e8d3',
    grey_dim = '#3a3a3a',
    role_punct = '#acaca2',
    role_comment = '#7a7a7a',
    role_fn = '#dcbd93',
    role_string = '#a8bcac',
    role_const = '#cca598',
    role_keyword = '#b3a6b0',
    role_def = '#a8b0b8',
    role_type = '#93a5a0',
}, ok and palette or {})

local function mode(accent)
    return {
        a = { fg = p.bg, bg = accent, gui = 'bold' },
        b = { fg = accent, bg = p.sel },
        c = { fg = p.fg, bg = p.grey_dim },
    }
end

local theme = {
    normal = mode(p.role_fn),
    insert = mode(p.role_string),
    visual = mode(p.role_keyword),
    replace = mode(p.role_const),
    command = mode(p.role_def),
    terminal = mode(p.role_type),
    inactive = {
        a = { fg = p.role_comment, bg = p.bg },
        b = { fg = p.role_comment, bg = p.bg },
        c = { fg = p.role_comment, bg = p.bg },
    },
}

require('lualine').setup({
    options = {
        theme = theme,
    },
    sections = {
        lualine_a = { 'mode' },
        lualine_b = {
            'branch',
            {
                'diff',
                colored = true,
                -- sanzo's DiffAdd / DiffChange / DiffDelete
                diff_color = {
                    added = { fg = p.role_string },
                    modified = { fg = p.role_def },
                    removed = { fg = p.role_const },
                },
            },
            {
                'diagnostics',
                colored = true,
                diagnostics_color = {
                    error = { fg = p.role_const },
                    warn = { fg = p.role_fn },
                    info = { fg = p.role_def },
                    hint = { fg = p.role_punct },
                },
            },
        },
        lualine_c = { 'filename' },
        lualine_x = { 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { 'filename' },
        lualine_x = { 'location' },
        lualine_y = {},
        lualine_z = {},
    },
})
