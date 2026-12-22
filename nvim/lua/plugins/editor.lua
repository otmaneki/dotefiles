-- Editing tools: file tree, terminal, pairs, TODO comments, diagnostics list, tasks.

local lazygit -- the lazygit terminal, created on first use and reused afterwards

local function toggle_lazygit()
    lazygit = lazygit
        or require("toggleterm.terminal").Terminal:new({
            cmd = "lazygit",
            hidden = true, -- not toggled by <C-\> / <leader>tt
            direction = "float",
            on_open = function()
                vim.cmd("startinsert!")
            end,
        })
    lazygit:toggle()
end

return {
    -- File tree
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        cmd = "Neotree",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        },
        keys = {
            { "<leader>e", "<cmd>Neotree filesystem reveal left<CR>", desc = "File tree (reveal current file)" },
        },
        init = function()
            -- `nvim some/dir` shows the tree rather than netrw's listing. The
            -- plugin is otherwise loaded on first use, so load it here when
            -- Neovim was started on a directory.
            vim.api.nvim_create_autocmd("BufEnter", {
                group = vim.api.nvim_create_augroup("user_neotree_directory", { clear = true }),
                once = true,
                callback = function()
                    local arg = vim.fn.argv(0) --[[@as string]]
                    local stat = arg ~= "" and vim.uv.fs_stat(arg)
                    if stat and stat.type == "directory" and not package.loaded["neo-tree"] then
                        require("neo-tree")
                    end
                end,
            })
        end,
        opts = {},
    },

    -- Floating terminal, plus lazygit in its own terminal
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        cmd = { "ToggleTerm", "TermExec" },
        keys = {
            { "<C-\\>", desc = "Toggle terminal" }, -- defined by `open_mapping` below
            { "<leader>tt", "<cmd>ToggleTerm<CR>", desc = "Toggle terminal" },
            { "<leader>gs", toggle_lazygit, desc = "Lazygit" },
        },
        opts = {
            open_mapping = [[<C-\>]], -- works from inside the terminal too
            autochdir = false,
            direction = "float",
            float_opts = {
                border = "curved",
                title_pos = "center",
            },
        },
    },

    -- Auto-close brackets and quotes
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {
            fast_wrap = {}, -- <M-e> wraps the next thing in the pair just typed
            disable_filetype = { "TelescopePrompt", "vim" },
        },
    },

    -- Highlight and list TODO / FIXME / HACK / NOTE comments
    {
        "folke/todo-comments.nvim",
        event = "VeryLazy",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {},
        keys = {
            { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "Find TODO comments" },
            {
                "]t",
                function()
                    require("todo-comments").jump_next()
                end,
                desc = "Next TODO comment",
            },
            {
                "[t",
                function()
                    require("todo-comments").jump_prev()
                end,
                desc = "Previous TODO comment",
            },
        },
    },

    -- Diagnostics list
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {},
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics (workspace)" },
            { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Diagnostics (this buffer)" },
        },
    },

    -- Task runner (make, go, npm, cargo, ... targets)
    {
        "stevearc/overseer.nvim",
        cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen", "OverseerShell", "OverseerTaskAction" },
        opts = {},
        keys = {
            { "<leader>rb", "<cmd>OverseerRun<CR>", desc = "Run task" },
            { "<leader>ro", "<cmd>OverseerToggle<CR>", desc = "Toggle task output" },
        },
    },
}
