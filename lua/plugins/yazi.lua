local open = false

local function float_geometry()
    local width = math.max(1, math.floor(vim.o.columns * 0.9))
    local height = math.max(1, math.floor(vim.o.lines * 0.9))
    return {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
    }
end

local function yazi(dir)
    if vim.fn.executable("yazi") == 0 then
        vim.notify("yazi not found on PATH", vim.log.levels.ERROR)
        return
    end
    if open then
        return
    end

    local chooser = vim.fn.tempname()

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    local win = vim.api.nvim_open_win(buf, true, vim.tbl_extend("force", float_geometry(), {
        style = "minimal",
        border = "rounded",
    }))

    local resize_autocmd = vim.api.nvim_create_autocmd("VimResized", {
        callback = function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_set_config(win, float_geometry())
            end
        end,
    })

    local job = vim.fn.jobstart({ "yazi", "--chooser-file", chooser, dir or vim.fn.getcwd() }, {
        term = true,
        on_exit = function()
            vim.schedule(function()
                open = false
                pcall(vim.api.nvim_del_autocmd, resize_autocmd)
                if vim.api.nvim_win_is_valid(win) then
                    vim.api.nvim_win_close(win, true)
                end
                if vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
                local ok, files = pcall(vim.fn.readfile, chooser)
                os.remove(chooser)
                for _, f in ipairs(ok and files or {}) do
                    if f ~= "" then
                        vim.cmd.edit(vim.fn.fnameescape(f))
                    end
                end
            end)
        end,
    })

    if job <= 0 then
        open = false
        pcall(vim.api.nvim_del_autocmd, resize_autocmd)
        if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
        os.remove(chooser)
        vim.notify("failed to start yazi", vim.log.levels.ERROR)
        return
    end

    open = true
    vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>-", function()
    local dir = vim.fn.expand("%:p:h")
    yazi(vim.fn.isdirectory(dir) == 1 and dir or nil)
end, { desc = "Yazi (file dir)" })
