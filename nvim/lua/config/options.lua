-- Editor options. Nothing here depends on a plugin.

-- Leader keys must be set before plugins load so their keymaps pick them up.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Format-on-save master switch, read by lua/plugins/formatting.lua.
-- Toggle at runtime with <leader>uf.
vim.g.autoformat = true

local opt = vim.o

-- Indentation. Filetype plugins (Go, Makefiles, ...) override these per buffer.
opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4

-- Gutter
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes" -- always shown, so text does not shift when signs appear
opt.cursorline = true

-- Search: case-insensitive unless the pattern contains an uppercase letter
opt.ignorecase = true
opt.smartcase = true

-- Windows
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 5
opt.winborder = "rounded" -- default border of every floating window (hover, diagnostics, ...)

-- Editing
opt.undofile = true -- undo history survives restarts
opt.confirm = true -- ask to save instead of failing on :q with unsaved changes
opt.updatetime = 250 -- faster CursorHold (git blame, diagnostics on the current line)

-- UI
opt.showmode = false -- the statusline already shows the mode

-- Project-local config: a trusted `.nvim.lua` in a project (or a parent
-- directory) is sourced on startup. Use it for per-repo overrides such as
-- gopls build tags. Nvim asks before running a file it has not seen: see :help trust
opt.exrc = true

-- To share the system clipboard with every yank and paste, uncomment:
-- opt.clipboard = "unnamedplus"

-- Diagnostics (LSP servers and linters both report through this)
local severity = vim.diagnostic.severity
vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { spacing = 2, source = "if_many" }, -- message at the end of the line
    float = { source = true },
    signs = {
        text = {
            [severity.ERROR] = "󰅚",
            [severity.WARN] = "󰀪",
            [severity.INFO] = "󰋽",
            [severity.HINT] = "󰌶",
        },
    },
    -- ]d / [d open the full message after jumping
    jump = {
        on_jump = function(diagnostic, bufnr)
            if diagnostic then
                vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
            end
        end,
    },
})
