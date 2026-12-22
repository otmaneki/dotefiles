-- Linters that are not language servers. Their findings show up as diagnostics.
--
-- `linters_by_ft` maps a filetype to nvim-lint linter names. `linters` adjusts
-- a linter: a table is merged into its definition, a function receives it.
-- Language packs in lua/plugins/lang/ fill both in (see lang/go.lua).

return {
    {
        "mfussenegger/nvim-lint",
        event = { "BufReadPost", "BufWritePost" },
        opts = {
            linters_by_ft = {},
            linters = {},
        },
        config = function(_, opts)
            local lint = require("lint")
            lint.linters_by_ft = opts.linters_by_ft

            -- Overrides are applied the first time a linter is needed: loading a
            -- linter definition can be slow (golangci-lint shells out for its version).
            local pending = opts.linters
            local function prepare(filetype)
                for _, name in ipairs(lint.linters_by_ft[filetype] or {}) do
                    local override = pending[name]
                    if override then
                        pending[name] = nil
                        local linter = lint.linters[name]
                        if type(linter) == "function" then
                            linter = linter() -- some linters are defined as a function returning the linter
                        end
                        if type(override) == "function" then
                            override(linter)
                        else
                            linter = vim.tbl_deep_extend("force", linter or {}, override)
                        end
                        lint.linters[name] = linter
                    end
                end
            end

            vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
                group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
                callback = function(args)
                    prepare(vim.bo[args.buf].filetype)
                    lint.try_lint()
                end,
            })
        end,
    },
}
