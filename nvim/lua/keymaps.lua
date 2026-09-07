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
