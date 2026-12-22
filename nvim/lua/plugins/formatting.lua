-- Formatting.
--
--   <leader>gf   format the buffer (or the visual selection) now
--   <leader>uf   toggle format-on-save for this session
--
-- `formatters_by_ft` says which tool formats which filetype; a filetype without
-- an entry is formatted by its language server, if that can format.
-- `autoformat` lists the filetypes that are also formatted on every save.
-- `code_actions_on_save` runs LSP code actions before that, per filetype
-- (the equivalent of VS Code's "editor.codeActionsOnSave").
--
-- Set `vim.b.autoformat = false` to exempt a single buffer.

local prettier_filetypes = {
    "css",
    "graphql",
    "handlebars",
    "html",
    "javascript",
    "javascriptreact",
    "json",
    "jsonc",
    "less",
    "markdown",
    "mdx",
    "scss",
    "typescript",
    "typescriptreact",
    "vue",
    "yaml",
}

local formatters_by_ft = { lua = { "stylua" } }
for _, ft in ipairs(prettier_filetypes) do
    formatters_by_ft[ft] = { "prettier" }
end

return {
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        keys = {
            {
                "<leader>gf",
                function()
                    require("conform").format({ async = true })
                end,
                mode = { "n", "x" },
                desc = "Format buffer / selection",
            },
            {
                "<leader>uf",
                function()
                    vim.g.autoformat = not vim.g.autoformat
                    vim.notify("Format on save " .. (vim.g.autoformat and "enabled" or "disabled"))
                end,
                desc = "Toggle format on save",
            },
        },
        opts_extend = { "autoformat" },
        opts = {
            formatters_by_ft = formatters_by_ft,
            default_format_opts = { lsp_format = "fallback" },
            autoformat = { "zig" },
            code_actions_on_save = {},
        },
        config = function(_, opts)
            local on_save = {}
            for _, ft in ipairs(opts.autoformat) do
                on_save[ft] = true
            end
            local code_actions = opts.code_actions_on_save
            opts.autoformat, opts.code_actions_on_save = nil, nil -- ours, not conform's

            opts.format_on_save = function(bufnr)
                local ft = vim.bo[bufnr].filetype
                if not vim.g.autoformat or vim.b[bufnr].autoformat == false or not on_save[ft] then
                    return
                end
                if code_actions[ft] then
                    require("util.lsp").apply_code_actions(bufnr, code_actions[ft])
                end
                return { timeout_ms = 2000 }
            end

            require("conform").setup(opts)
        end,
    },
}
