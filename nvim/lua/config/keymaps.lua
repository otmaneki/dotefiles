-- Keymaps that do not depend on a plugin. Plugin keymaps live next to the
-- plugin in lua/plugins/, and filetype keymaps in after/ftplugin/.
--
-- Every mapping has a `desc`: press <leader> and wait to browse them (which-key),
-- or <leader>fk to search them.

local map = vim.keymap.set

map("i", "jj", "<Esc>", { desc = "Exit insert mode" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Windows
map("n", "<leader>v", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader><Left>", "<cmd>vertical resize +20<CR>", { desc = "Widen window" })
map("n", "<leader><Right>", "<cmd>vertical resize -20<CR>", { desc = "Narrow window" })
map("n", "<leader><Up>", "<cmd>resize +10<CR>", { desc = "Taller window" })
map("n", "<leader><Down>", "<cmd>resize -10<CR>", { desc = "Shorter window" })

map("n", "<C-q>", "<cmd>copen<CR>", { desc = "Open quickfix list" })

-- Comments are built into Neovim (gcc / gc{motion}); these are shortcuts for them.
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<leader>/", "gc", { remap = true, desc = "Toggle comment" })

-- Toggles
map("n", "<leader>uh", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
map("n", "<leader>ud", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })
map("n", "<leader>uw", "<cmd>setlocal wrap!<CR>", { desc = "Toggle line wrap" })
map("n", "<leader>us", "<cmd>setlocal spell!<CR>", { desc = "Toggle spell check" })

-- Terminal: double <Esc> leaves terminal mode. A single <Esc> still reaches the
-- program running in the terminal (lazygit, fzf, a nested vim, ...).
local DOUBLE_ESC_MS = 300
local last_esc = 0
map("t", "<Esc>", function()
    local now = vim.uv.now()
    if now - last_esc <= DOUBLE_ESC_MS then
        last_esc = 0
        return "<C-\\><C-n>"
    end
    last_esc = now
    return "<Esc>"
end, { expr = true, desc = "Double <Esc> leaves terminal mode" })
