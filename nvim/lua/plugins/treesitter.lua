return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").install({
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
                "terraform",
            })

            vim.api.nvim_create_autocmd("FileType", {
                pattern = "*",
                callback = function()
                    pcall(vim.treesitter.start)
                    pcall(function()
                        vim.bo.indentexpr = "v:lua.vim.treesitter.indentexpr()"
                    end)
                end,
            })
        end
    },
}
