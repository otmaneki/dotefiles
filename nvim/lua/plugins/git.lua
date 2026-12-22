-- Git: signs and hunk actions in the buffer, diff views, :Git.
-- Lazygit (<leader>gs) is defined with the terminal in editor.lua and the git
-- pickers (<leader>ga / gb / gh) in telescope.lua.

return {
    {
        "tpope/vim-fugitive",
        cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite", "Ggrep", "GMove", "GDelete", "GBrowse" },
        keys = {
            { "<leader>gc", "<cmd>Git commit<CR>", desc = "Commit" },
        },
    },

    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "│" },
                change = { text = "│" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
                untracked = { text = "┆" },
            },
            update_debounce = 1,
            current_line_blame_opts = { delay = 10 },
            current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
            on_attach = function(bufnr)
                local gs = require("gitsigns")

                local function map(mode, lhs, rhs, desc)
                    vim.keymap.set(mode, lhs, rhs, { buf = bufnr, desc = desc })
                end

                -- Navigation (falls back to the built-in ]c / [c in diff mode)
                map("n", "]c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "]c", bang = true })
                    else
                        gs.nav_hunk("next")
                    end
                end, "Next hunk")
                map("n", "[c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "[c", bang = true })
                    else
                        gs.nav_hunk("prev")
                    end
                end, "Previous hunk")

                -- Hunks
                map("n", "<leader>hs", gs.stage_hunk, "Stage / unstage hunk")
                map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
                map("x", "<leader>hs", function()
                    gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Stage selected lines")
                map("x", "<leader>hr", function()
                    gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Reset selected lines")
                -- gitsigns marks this one as deprecated: <leader>hs on a staged hunk unstages it too
                map("n", "<leader>gu", function()
                    ---@diagnostic disable-next-line: deprecated
                    gs.undo_stage_hunk()
                end, "Undo last staged hunk")
                map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
                map("n", "<leader>gP", gs.preview_hunk_inline, "Preview hunk inline (shows deleted lines)")

                -- Buffer
                map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
                map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
                map("n", "<leader>gd", gs.diffthis, "Diff against index")
                map("n", "<leader>gD", function()
                    gs.diffthis("~")
                end, "Diff against last commit")

                -- Blame
                map("n", "<leader>gL", function()
                    gs.blame_line({ full = true })
                end, "Blame line (full)")
                map("n", "<leader>gl", gs.toggle_current_line_blame, "Toggle line blame")

                -- Text object: ih = the hunk under the cursor
                map({ "o", "x" }, "ih", gs.select_hunk, "Hunk")
            end,
        },
    },

    {
        "sindrets/diffview.nvim",
        cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles", "DiffviewFocusFiles" },
        opts = {},
        keys = {
            { "<leader>gv", "<cmd>DiffviewOpen<CR>", desc = "Diff view (working tree)" },
            { "<leader>gV", "<cmd>DiffviewClose<CR>", desc = "Close diff view" },
            { "<leader>gH", "<cmd>DiffviewFileHistory %<CR>", desc = "History of this file" },
        },
    },
}
