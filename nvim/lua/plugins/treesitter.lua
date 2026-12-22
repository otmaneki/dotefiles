-- Treesitter: parsers for syntax highlighting and indentation.
--
-- Parsers in `ensure_installed` are installed up front. Any other language is
-- installed the first time a file of that type is opened (`auto_install`), so
-- this list only needs the ones you want ready before you need them.
-- Language packs in lua/plugins/lang/ append to it.

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- the plugin does not support lazy-loading
        build = ":TSUpdate",
        opts_extend = { "ensure_installed", "no_indent" },
        opts = {
            ensure_installed = {
                "bash",
                "c",
                "css",
                "dockerfile",
                "elixir",
                "git_config",
                "git_rebase",
                "gitattributes",
                "gitcommit",
                "html",
                "javascript",
                "jq",
                "jsdoc",
                "json",
                "lua",
                "make",
                "proto",
                "python",
                "regex",
                "sql",
                "terraform",
                "toml",
                "tsx",
                "typescript",
                "vim",
                "vimdoc",
                "yaml",
                "zig",
            },
            auto_install = true,
            -- Filetypes that keep Neovim's own indent script instead of the treesitter one.
            no_indent = {},
        },
        config = function(_, opts)
            local ts = require("nvim-treesitter")
            ts.install(opts.ensure_installed)

            local no_indent = {}
            for _, ft in ipairs(opts.no_indent) do
                no_indent[ft] = true
            end

            local function start(buf, lang)
                if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
                    return
                end
                if not no_indent[vim.bo[buf].filetype] and vim.treesitter.query.get(lang, "indents") then
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end

            local installing = {} -- lang -> true while an install is running

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
                desc = "Start treesitter, installing the parser first if needed",
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang then
                        return
                    end
                    if vim.treesitter.language.add(lang) then
                        start(args.buf, lang)
                    elseif
                        opts.auto_install
                        and not installing[lang]
                        and vim.list_contains(ts.get_available(), lang)
                    then
                        installing[lang] = true
                        ts.install(lang):await(function()
                            installing[lang] = nil
                            vim.schedule(function()
                                if vim.treesitter.language.add(lang) then
                                    start(args.buf, lang)
                                end
                            end)
                        end)
                    end
                end,
            })
        end,
    },
}
