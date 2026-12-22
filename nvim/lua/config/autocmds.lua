-- Autocommands that do not depend on a plugin.

local group = vim.api.nvim_create_augroup("user_config", { clear = true })

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    desc = "Highlight yanked text",
    callback = function()
        vim.hl.hl_op({ higroup = "Visual", timeout = 200 })
    end,
})

-- Reopen a file at the position it was last left. Git commit messages and
-- rebase todo lists are a new text every time, so they start at the top.
vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    desc = "Restore last cursor position",
    callback = function(args)
        -- 'filetype' is not set yet when this runs, so ask the detection directly
        local filetype = vim.filetype.match({ buf = args.buf })
        if filetype == "gitcommit" or filetype == "gitrebase" then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
