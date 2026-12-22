-- lua_ls overrides. Knowledge of the Neovim API and of installed plugins comes
-- from lazydev.nvim (lua/plugins/lsp.lua), so no `globals = { "vim" }` is needed.

---@type vim.lsp.Config
return {
    settings = {
        Lua = {
            diagnostics = { disable = { "unused-local" } },
        },
    },
}
