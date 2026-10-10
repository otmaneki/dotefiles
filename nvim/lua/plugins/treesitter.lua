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
                "markdown",
                "markdown_inline",
                "python",
                "proto",
                "yaml",
                "typescript",
                "tsx",
                "rust",
                "zig",
                "jq",
                "terraform",
            })

            -- Filetypes with a known-good built-in/ftplugin indent script that we
            -- don't want clobbered by treesitter's indentexpr (e.g. Go's closing
            -- braces get dedented to column 0 with the treesitter indent queries).
            local skip_ts_indentexpr = {
                go = true,
            }

            vim.api.nvim_create_autocmd("FileType", {
                pattern = "*",
                callback = function(args)
                    pcall(vim.treesitter.start)
                    if skip_ts_indentexpr[args.match] then
                        return
                    end
                    pcall(function()
                        vim.bo.indentexpr = "v:lua.vim.treesitter.indentexpr()"
                    end)
                end,
            })
        end
    },
}
