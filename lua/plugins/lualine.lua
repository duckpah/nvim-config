vim.pack.add({
    'https://github.com/nvim-lualine/lualine.nvim'
})

-- Theme: sanzo (see lua/plugins/colorscheme.lua) ships no lualine theme,
-- and lualine's `auto` theme doesn't suit it: `auto` takes its accent from
-- PmenuSel (#404040, near-black) and its bar background from sanzo's
-- StatusLine (#c4c4c4, a light grey that clashes with the #2b2a2a editor).
--
-- So spell the theme out from sanzo's own palette, using its semantic
-- roles (lua/sanzo/groups.lua) as the mode accents:
--   normal   role_fn      #dcbd93  (Function/Title, ModeMsg)
--   insert   role_string  #a8bcac  (String, DiffAdd, DiagnosticOk)
--   visual   role_keyword #b3a6b0  (TabLineSel)
--   replace  role_const   #cca598  (DiagnosticError, DiffDelete)
--   command  role_def     #a8b0b8  (DiagnosticInfo)
--   terminal role_type    #93a5a0  (Type)
-- Section b sits on `sel` (#404040, sanzo's selection colour) and the
-- filler section c on `grey_dim` (#3a3a3a) with the bone `fg` (#e8e8d3):
-- one step above the editor bg, all in-palette. Inactive windows drop to
-- the comment grey on the editor bg, like sanzo's WinBarNC.
--
-- Colours come from sanzo.palette when it is available (it is loaded
-- before this file in init.lua), so a palette tweak upstream propagates
-- here; the literals are the same values, as a fallback.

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
        -- icons and the default (powerline) separators are left as-is;
        -- set section_separators/component_separators to '' for a flat bar.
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
                -- sanzo's DiagnosticError/Warn/Info; hint uses role_punct
                -- rather than sanzo's DiagnosticHint grey, which is almost
                -- invisible on the `sel` section-b background.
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
