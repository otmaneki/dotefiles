-- Interface: statusline, buffer tabs and the keymap popup.

return {
    { "nvim-tree/nvim-web-devicons", lazy = true },

    -- Statusline
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            options = {
                theme = "auto", -- follows the active colorscheme
                globalstatus = true, -- one statusline for the whole screen
            },
        },
    },

    -- Buffer tabs along the top
    {
        "romgrk/barbar.nvim",
        -- Tracks the default branch: the latest release (v1.9.1) predates the
        -- fix for Neovim 0.13, which removed the BufModifiedSet event it used.
        event = "VeryLazy",
        dependencies = { "lewis6991/gitsigns.nvim", "nvim-tree/nvim-web-devicons" },
        init = function()
            vim.g.barbar_auto_setup = false -- set up through `opts` below
        end,
        opts = {
            sidebar_filetypes = { ["neo-tree"] = true }, -- keep tabs clear of the file tree
        },
        keys = {
            { "[b", "<cmd>BufferPrevious<CR>", desc = "Previous buffer" },
            { "]b", "<cmd>BufferNext<CR>", desc = "Next buffer" },
            { "<leader>bd", "<cmd>BufferClose<CR>", desc = "Close buffer" },
            { "<leader>bo", "<cmd>BufferCloseAllButCurrentOrPinned<CR>", desc = "Close other buffers" },
            { "<leader>bp", "<cmd>BufferPick<CR>", desc = "Pick buffer" },
            { "<leader>bP", "<cmd>BufferPin<CR>", desc = "Pin / unpin buffer" },
            { "<leader>b<", "<cmd>BufferMovePrevious<CR>", desc = "Move buffer left" },
            { "<leader>b>", "<cmd>BufferMoveNext<CR>", desc = "Move buffer right" },
        },
    },

    -- Popup listing the available keymaps after a prefix such as <leader>.
    -- Other files add their own group names through `opts.spec`.
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts_extend = { "spec" },
        opts = {
            spec = {
                { "<leader>b", group = "buffer" },
                { "<leader>c", group = "code" },
                { "<leader>d", group = "debug" },
                { "<leader>f", group = "find" },
                { "<leader>g", group = "git" },
                { "<leader>h", group = "hunk" },
                { "<leader>m", group = "man pages / tags" },
                { "<leader>r", group = "rename / run" },
                { "<leader>t", group = "test / terminal" },
                { "<leader>u", group = "toggle" },
                { "<leader>x", group = "diagnostics" },
            },
        },
        keys = {
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Keymaps of this buffer",
            },
        },
    },
}
