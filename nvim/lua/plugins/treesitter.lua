return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            local config = require("nvim-treesitter.configs")
            config.setup({
                ensure_installed = {
                    "lua",
                    "c",
                    "javascript",
                    "elixir",
                    "dockerfile",
                    "go",
                    "gomod",
                    "gosum",
                    "gowork",
                    "gitcommit",
                    "gitattributes",
                    "git_rebase",
                    "git_config",
                    "jsdoc",
                    "make",
                    "python",
                    "proto",
                    "yaml",
                    "typescript",
                    "tsx",
                    "rust",
                    "jq",
                    "terraform"
                },
                highlight = { enable = true, use_languagetree = true },
                indent = { enable = true },
            })
        end
    },
}
