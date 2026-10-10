vim.g.mapleader = " "

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.termguicolors = true

vim.keymap.set('i', 'jj', '<Esc>', {})
vim.keymap.set('n', '<leader>t', '<cmd>ToggleTerm autochdir=false size=20 direction=float name=terminal<CR>', {})
vim.keymap.set('n', '<leader>v', '<cmd>vsplit<CR>', {})
vim.keymap.set('n', '<leader>h', '<cmd>nohlsearch<CR>', {})
vim.keymap.set('n', '<C-q>', '<cmd>copen<CR>', {})
-- FIXME: This is just a hacky solution need to return proper Lua module from the original file and do just some small mapping here
vim.keymap.set('n', '<leader>fi', function() require("docker-extension").show_docker_images({}) end, {})
vim.keymap.set('n', '<leader>im', function() require("telescope").extensions.goimpl.goimpl({}) end, { noremap = true, silent = true })

-- Open godoc.nvim's :GoDoc for the symbol under the cursor, e.g. cursor on
-- "io.Reader" or "sync.Mutex" resolves the "pkg.Symbol" pair; a bare word
-- (cursor on just "io" or "Reader") falls back to <cword>.
local function godoc_symbol_under_cursor()
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2] + 1
    local init = 1
    while true do
        local s, e = line:find('[%w_]+%.[%w_]+', init)
        if not s then break end
        if col >= s and col <= e then
            return line:sub(s, e)
        end
        init = e + 1
    end
    return vim.fn.expand('<cword>')
end

vim.keymap.set('n', '<leader>gd', function()
    if vim.bo.filetype ~= 'go' then
        vim.notify('GoDoc: not a Go buffer', vim.log.levels.WARN)
        return
    end
    vim.cmd('GoDoc ' .. godoc_symbol_under_cursor())
end, { desc = 'Open GoDoc for symbol under cursor' })
vim.keymap.set('n', '<leader><left>', ':vertical resize +20<cr>')
vim.keymap.set('n', '<leader><right>', ':vertical resize -20<cr>')
vim.keymap.set('n', '<leader><up>', ':resize +10<cr>')
vim.keymap.set('n', '<leader><down>', ':resize -10<cr>')

-- Double-Esc exits terminal mode; a single Esc still passes through to the
-- terminal job (needed for vim-in-terminal, fzf, htop, and other TUIs that
-- rely on receiving a raw Esc byte).
local term_esc_state = { last_esc_at = 0 }
local DOUBLE_ESC_MS = 300

local function terminal_escape()
    local now = vim.uv.now()
    if (now - term_esc_state.last_esc_at) <= DOUBLE_ESC_MS then
        term_esc_state.last_esc_at = 0
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true), "n", false)
    else
        term_esc_state.last_esc_at = now
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
    end
end

vim.keymap.set('t', '<Esc>', terminal_escape, { noremap = true })
