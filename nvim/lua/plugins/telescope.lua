-- Fuzzy finder. <leader>f... finds things; a few git pickers live under <leader>g.

local function builtin(name, opts)
    return function()
        require("telescope.builtin")[name](opts)
    end
end

return {
    {
        "nvim-telescope/telescope.nvim",
        version = "*", -- latest release
        event = "VeryLazy", -- so vim.ui.select (code actions, ...) uses Telescope from the start
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope-ui-select.nvim",
            -- default branch: the last tagged release (2024) still calls a deprecated Neovim API
            "nvim-telescope/telescope-live-grep-args.nvim",
            "piersolenski/telescope-import.nvim",
        },
        keys = {
            -- Files and text
            { "<leader>ff", builtin("find_files"), desc = "Files" },
            { "<leader>fo", builtin("oldfiles"), desc = "Recent files" },
            { "<leader>fb", builtin("buffers"), desc = "Buffers" },
            {
                "<leader>fw",
                function()
                    require("telescope").extensions.live_grep_args.live_grep_args()
                end,
                desc = "Grep (accepts rg arguments)",
            },
            { "<leader>fm", builtin("marks"), desc = "Marks" },
            { "<leader>fq", builtin("quickfix"), desc = "Quickfix list" },
            { "<leader>fd", builtin("diagnostics"), desc = "Diagnostics" },
            { "<leader>fR", builtin("resume"), desc = "Resume last picker" },

            -- Help
            { "<leader>fk", builtin("keymaps"), desc = "Keymaps" },
            { "<leader>fH", builtin("help_tags"), desc = "Help pages" },
            { "<leader>fh", builtin("man_pages"), desc = "Man pages" },
            { "<leader>mp", builtin("man_pages"), desc = "Man pages" },
            { "<leader>fc", builtin("colorscheme", { enable_preview = true }), desc = "Colorschemes (live preview)" },

            { "<leader>s", builtin("spell_suggest"), desc = "Spelling suggestions" },
            { "<leader>ci", "<cmd>Telescope import<CR>", desc = "Add import used elsewhere in the project" },

            -- Git
            { "<leader>ga", builtin("git_status"), desc = "Changed files" },
            { "<leader>gb", builtin("git_branches"), desc = "Branches" },
            { "<leader>gh", builtin("git_bcommits"), desc = "Commits touching this file" },

            -- Own pickers (lua/util/)
            {
                "<leader>fi",
                function()
                    require("util.docker").images()
                end,
                desc = "Docker images (run one)",
            },
        },
        opts = function()
            local lga_actions = require("telescope-live-grep-args.actions")
            return {
                extensions = {
                    ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
                    live_grep_args = {
                        auto_quoting = true,
                        mappings = {
                            i = {
                                ["<C-k>"] = lga_actions.quote_prompt(),
                                ["<C-i>"] = lga_actions.quote_prompt({ postfix = " --iglob " }),
                            },
                        },
                    },
                    import = {
                        insert_at_top = true, -- add the import at the top, keep the cursor in place
                        custom_languages = {
                            {
                                regex = [[^(?:import(?:[\"'\s]*([\w*{}\n, ]+)from\s*)?[\"'\s](.*?)[\"'\s].*)]],
                                filetypes = { "typescript", "typescriptreact", "javascript", "react" },
                                extensions = { "js", "ts" }, -- as listed by `rg --type-list`
                            },
                        },
                    },
                },
            }
        end,
        config = function(_, opts)
            local telescope = require("telescope")
            telescope.setup(opts)
            telescope.load_extension("ui-select")
            telescope.load_extension("live_grep_args")
            telescope.load_extension("import")
        end,
    },
}
