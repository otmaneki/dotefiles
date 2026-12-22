-- gopls overrides, merged over nvim-lspconfig's defaults.
-- Reference: https://github.com/golang/tools/blob/master/gopls/doc/settings.md
--
-- A project that needs different values (other build tags, say) can override
-- them from a `.nvim.lua` at its root:
--
--   vim.lsp.config("gopls", { settings = { gopls = { buildFlags = { "-tags=e2e" } } } })

---@type vim.lsp.Config
return {
    settings = {
        gopls = {
            -- Files behind a build tag (//go:build integration) are invisible to
            -- gopls unless the tag is listed here: no diagnostics, no completion,
            -- no go-to-definition. Comma-separate several tags.
            buildFlags = { "-tags=integration,integration_test" },
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
            completeUnimported = true,
            directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
            -- Shown above the code; <leader>cl runs the one on the cursor line
            codelenses = {
                gc_details = false,
                generate = true,
                regenerate_cgo = true,
                run_govulncheck = true,
                test = true,
                tidy = true,
                upgrade_dependency = true,
                vendor = true,
            },
            -- Inlay hints; off until toggled with <leader>uh (or `inlay_hints` in lua/plugins/lsp.lua)
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
            analyses = {
                nilness = true,
                unusedparams = true,
                unusedwrite = true,
                useany = true,
            },
        },
    },
}
